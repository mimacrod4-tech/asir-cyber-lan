# Cyber multidisciplinar con VDI local — scripts e configuracións

Proxecto de fin de ciclo de ASIR (IES de Teis, Vigo) — Miguel Macías Rodríguez, decembro 2026.

Este repositorio recolle os scripts e ficheiros de configuración **completos** que na memoria
(capítulo 7, «Código») aparecen só como bloques representativos.

| Ruta | Apartado da memoria | Contido |
| --- | --- | --- |
| `switches/core.txt` | 7.1.1 | Switch Core (capa 2): VLAN, troncais, LACP e portos sen uso |
| `switches/xestion_segura_todos_os_switches.txt` | 7.1.2 | SSH, ACL de xestión e contrasinais cifrados |
| `switches/acc1.txt` a `acc4.txt` | 7.1.3 | Switches de acceso (Packet Tracer) |
| `proxmox/iommu_vfio.txt` | 7.2 | IOMMU, VFIO e passthrough de GPU en Proxmox VE |
| `pfsense/aliases_e_regras.txt` | 7.3 | Alias e regras de cada VLAN en pfSense |
| `zabbix/zabbix_agent2_userparameters.conf` | 7.4 | Métricas de GPU e latencia para Zabbix |
| `database/01_schema_e_datos_iniciais.sql` | 7.5.1 | Esquema de `cyber_db` e datos iniciais |
| `database/02_cola_ad_procedementos_triggers_eventos.sql` | 7.5.2 | Cola de AD, procedemento de alta, triggers, evento e contas |
| `scripts/sincronizar_ad.ps1` | 7.5.3 | Sincronización BD → Active Directory |
| `web/formulario_alta.php` | 7.5.4 | Formulario de alta de clientes (laboratorio) |

## Notas

- Os contrasinais son marcadores (`CAMBIAR`, `<contrasinal>`, `CONTRASINAL_SEGREDO`); non hai credenciais reais.
- A configuración dos switches está probada en Packet Tracer; no hardware real equivale á configuración do Omada.
- Orde de execución da base de datos: primeiro `01_…sql` e despois `02_…sql` (o evento precisa `event_scheduler=ON`).
- O formulario chama a `sp_alta_cliente`; a conta MariaDB `formulario` necesita `GRANT EXECUTE ON PROCEDURE cyber_db.sp_alta_cliente`.
