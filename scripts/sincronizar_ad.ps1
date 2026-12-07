# sincronizar_ad.ps1 (tarefa programada en AD1, cada minuto)
Import-Module ActiveDirectory
$cn = New-Object System.Data.Odbc.OdbcConnection("DSN=cyber_db;UID=svc_ad;PWD=$($env:CYBER_DB_PWD)")
$cn.Open()
$sql = "SELECT c.id_cola, c.accion, u.id_usuario, u.nome, u.apelidos, u.email, s.id_plan, p.cota_gb " +
 "FROM cola_ad c JOIN usuario u ON u.id_usuario = c.id_usuario " +
 "LEFT JOIN subscricion s ON s.id_usuario = u.id_usuario AND s.estado = 'ACTIVA' " +
 "LEFT JOIN plan p ON p.id_plan = s.id_plan WHERE c.estado = 'PENDENTE'"
$rd = (New-Object System.Data.Odbc.OdbcCommand($sql, $cn)).ExecuteReader()
$filas = @()
while ($rd.Read()) {
 $filas += [pscustomobject]@{ Cola=$rd[0]; Accion=$rd[1]; Id=$rd[2]; Nome=$rd[3];
 Apelidos=$rd[4]; Email=$rd[5]; Plan=$rd[6]; Cota=$rd[7] }
}
$rd.Close()

foreach ($f in $filas) {
 $login = 'cli{0:D5}' -f [int]$f.Id
 try {
 switch ($f.Accion) {
 'CREAR' {
 $tmp = -join ((48..57 + 65..90 + 97..122) | Get-Random -Count 12 | ForEach-Object { [char]$_ })
 New-ADUser -Name "$($f.Nome) $($f.Apelidos)" -SamAccountName $login `
 -UserPrincipalName "$login@cyber.lan" -EmailAddress $f.Email `
 -Path 'OU=OU-Clientes,DC=cyber,DC=lan' `
 -AccountPassword (ConvertTo-SecureString $tmp -AsPlainText -Force) `
 -ChangePasswordAtLogon $true -Enabled $true
 Add-ADGroupMember -Identity "GRP-PLAN-$($f.Plan)" -Members $login
 # Dataset persoal en TrueNAS con refquota = cota_gb (API de TrueNAS)
 }
 'DESACTIVAR' { Disable-ADAccount -Identity $login }
 'CAMBIAR_PLAN' {
 Get-ADPrincipalGroupMembership $login | Where-Object Name -like 'GRP-PLAN-*' |
 ForEach-Object { Remove-ADGroupMember -Identity $_ -Members $login -Confirm:$false }
                Add-ADGroupMember -Identity "GRP-PLAN-$($f.Plan)" -Members $login
                # Actualizar a refquota do dataset en TrueNAS
            }
        }
        $est = 'PROCESADO'; $msg = ''
    } catch { $est = 'ERRO'; $msg = $_.Exception.Message }
    $up = New-Object System.Data.Odbc.OdbcCommand(
        "UPDATE cola_ad SET estado='$est', data_proceso=NOW(), mensaxe=? WHERE id_cola=$($f.Cola)", $cn)
    [void]$up.Parameters.AddWithValue('@m', $msg.Substring(0, [Math]::Min(250, $msg.Length)))
    [void]$up.ExecuteNonQuery()
}
$cn.Close()
