<?php
$msg = '';
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $db = new PDO('mysql:host=localhost;dbname=cyber_db;charset=utf8mb4', 'formulario', 'CAMBIAR');
    // Alta de usuario + subscrición nunha transacción (procedemento de 02_*.sql)
    $st = $db->prepare('CALL sp_alta_cliente(?, ?, ?, ?, ?, ?)');
    $st->execute([
        $_POST['nome'], $_POST['apelidos'], $_POST['email'], $_POST['telefono'],
        password_hash($_POST['contrasinal'], PASSWORD_DEFAULT),
        (int) $_POST['plan']
    ]);
    $msg = 'Usuario rexistrado. Recibiranse os datos de acceso por correo.';
}
?>
<!doctype html><html lang="gl"><meta charset="utf-8"><title>Alta de cliente</title>
<h1>Alta de cliente</h1><p><?= htmlspecialchars($msg) ?></p>
<form method="post">
    Nome <input name="nome" required>
    Apelidos <input name="apelidos" required><br>
    Correo <input name="email" type="email" required>
    Teléfono <input name="telefono"><br>
    Contrasinal <input name="contrasinal" type="password" required>
    Plan <select name="plan">
        <option value="1">Estándar</option>
        <option value="2">Básico</option>
        <option value="3">Pro</option>
        <option value="4">Premium</option></select>
    <button>Enviar</button>
</form></html>
