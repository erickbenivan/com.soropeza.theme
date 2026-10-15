# Soropeza Theme for iDempiere

Fragment OSGi que le da un aspecto moderno al tema por defecto de iDempiere 13 (`iceblue_c`), sin reemplazarlo:

- Paleta neutra con un solo color de acento, bordes de 1px y esquinas redondeadas.
- Encabezado blanco y plano, pestañas subrayadas, toolbar de íconos planos.
- Grillas más limpias, campos con anillo de foco (sin fondo amarillo), grupos de campos como títulos de sección.
- Dashboard con gadgets en tarjetas, diálogos con sombra suave, login renovado.
- **Variante oscura** opcional, activable por usuario, rol u organización.

No incluye Java: sobrescribe las variables CSS de ZK 10.3 y de iDempiere desde
`iceblue_c/css/fragment/custom.css.dsp`, el punto de extensión que el propio tema carga al final.

## Requisitos

iDempiere 13 (ZK 10.3) con el tema por defecto `iceblue_c` (SysConfig `ZK_THEME` = `iceblue_c`).

## Instalación

1. Compilar: `mvn verify` (o exportar desde Eclipse). Genera `target/com.soropeza.theme-<versión>.jar`.
2. Instalar el jar como cualquier fragment (consola Felix o `plugins/` + `bundles.info`) y **reiniciar** el servidor: los fragments se adjuntan al host `org.adempiere.ui.zk` al arrancar.
3. Recargar el navegador limpiando la caché (Ctrl+Shift+R).

Para desinstalar, quitar el bundle y reiniciar: el tema vuelve a `iceblue_c` original.

## Modo oscuro

Menú **Diccionario de la Aplicación → Theme Customization** (ventana `User defined Theme`, tabla `AD_UserDef_Theme`), nuevo registro:

| Campo | Valor |
|---|---|
| Nombre | cualquiera, p. ej. `Modo oscuro` |
| Theme | `iceblue_c` |
| Stylesheet | `/css/modern-dark.css.dsp` |
| Usuario / Rol | a quién aplica (vacío = a todos) |
| Organización | `*`, salvo que quieras limitarlo a una organización |

Se aplica al volver a iniciar sesión. La pantalla de login sigue en claro.

## Login en pantalla dividida (opcional)

La tarjeta de login se renueva siempre. Para sumar además el panel de marca a la izquierda, entrar como
**System** y en **Theme Customization** crear un registro en el client System:

| Campo | Valor |
|---|---|
| Nombre | `Login moderno` |
| Theme | `iceblue_c` |
| Usuario / Rol | vacíos |
| Organización | `*` |

con un detalle (pestaña **Theme Customization Detail**):

| Current Value | Valor Nuevo |
|---|---|
| `zul/login/login.zul` | `zul/login/modern-login.zul` |

Después ejecutar **Reinicia Cache**: iDempiere guarda en caché que el login no tenía personalización.
El panel muestra el nombre, el eslogan y la versión reales de iDempiere; los textos salen en español o
inglés según el idioma del navegador. En pantallas de menos de 1024px se oculta y queda solo la tarjeta.

### Personalizar u ocultar el panel

**Ocultarlo:** desactivar el registro "Login moderno", o usar el SysConfig estándar
`APPLICATION_LOGIN_LEFT_PANEL_SHOWN` (`Y` visible, `H` colapsado, `I` oculto).

**Textos:** cada texto se reemplaza creando un mensaje en la ventana **Mensaje** (`AD_Message`),
traducible desde su pestaña Traducción. Si el mensaje no existe se usa el texto por defecto; si su texto
es `-`, ese elemento se oculta.

| Mensaje | Elemento | Por defecto |
|---|---|---|
| `SOP_LoginHeroName` | Nombre junto al logo | iDempiere |
| `SOP_LoginHeroSubtitle` | Línea debajo del nombre | Smart Suite ERP, CRM and SCM |
| `SOP_LoginHeroBadge` | Etiqueta chica | Código abierto · GPL v2 |
| `SOP_LoginHeroTitle` | Titular | Toda tu empresa, en un solo sistema |
| `SOP_LoginHeroText` | Bajada | ERP, CRM y SCM de código abierto… |
| `SOP_LoginHeroCard1Title` / `SOP_LoginHeroCard1Text` | Tarjeta 1 | Finanzas |
| `SOP_LoginHeroCard2Title` / `SOP_LoginHeroCard2Text` | Tarjeta 2 | Ventas y compras |
| `SOP_LoginHeroCard3Title` / `SOP_LoginHeroCard3Text` | Tarjeta 3 | Inventario |

Una tarjeta con título y texto en `-` no se muestra; si las tres quedan así, desaparece la fila.

**2Pack:** `2pack/2Pack_1.0.0.zip` crea los 11 mensajes (inglés + traducción `es_CO`) con los textos por
defecto y el SysConfig `SOP_LOGIN_HERO_COLOR`. Se importa a mano como System desde la ventana **Pack In**
(el plugin es un fragment y no puede aplicarlo solo al arrancar). Requiere el tipo de entidad `SOP`.
Los textos y SysConfig del panel se leen directo de la base en cada carga del login: los cambios se ven al recargar, sin Reinicia Cache.

**Logo y color (SysConfig, client System):**

| SysConfig | Uso |
|---|---|
| `ZK_LOGO_LARGE` | Estándar de iDempiere: logo grande (URL o `~./` ruta). Se muestra completo: en sus colores sobre un recuadro blanco, o en blanco sin recuadro. |
| `SOP_LOGIN_HERO_LOGO_WHITE` | `Y`/`N`: pintar el logo de blanco. Por defecto `Y` con el logo de iDempiere y `N` con uno propio. Usar `Y` solo con PNG/SVG de fondo transparente: un fondo opaco queda como un cuadrado blanco. |
| `SOP_LOGIN_HERO_COLOR` | Color base del panel en hex, p. ej. `#0F766E`. Por defecto `#1E40AF`. |

## Ventanas de registro de datos

El tema está pensado para usarse con las etiquetas **arriba** de cada campo, una opción nativa de
iDempiere: SysConfig `ZK_FIELD_LABEL_ABOVE_INPUT` = `Y` (nivel client, así cada empresa decide). Con eso:

- campos de 32px, etiquetas chicas en gris y más aire entre filas;
- los grupos de campos (`AD_FieldGroup`, tipo Collapse) se ven como tarjetas plegables;
- el toolbar se separa en grupos y **Guardar** se resalta cuando hay cambios para guardar;
- las grillas tienen encabezados discretos y una marca en la fila seleccionada.

Sin el SysConfig, las ventanas siguen con la etiqueta a la izquierda y el resto del estilo aplica igual.

## Gadgets del dashboard

El plugin trae tres gadgets que se dan de alta en la ventana **Dashboard Content** (por client, rol o
usuario), con el campo **Zul File Path**:

| Gadget | Zul File Path | Qué muestra |
|---|---|---|
| Indicadores | `/zul/sop/kpi.zul` | Pedidos de venta de hoy (vs. ayer), facturado del mes en la moneda contable (vs. los mismos días del mes anterior), pedidos completos con líneas por entregar y actividades de workflow pendientes. Las tres primeras tarjetas abren los registros. |
| Pendientes | `/zul/sop/pending.zul` | Últimos documentos sin completar (borrador, en proceso, inválido, en espera, aprobado). Pedidos, facturas, entregas y pagos con tercero e importe, más el resto de tablas de documentos vía `RV_Unprocessed`. Un clic abre el documento. |
| Desempeño | `/zul/sop/performance.zul` | Las mismas metas que el gadget Performance estándar (`MGoal`), como barras de progreso en lugar de medidores. Un clic abre el detalle. |

Todos respetan el acceso a datos del rol y salen en español o inglés según el idioma de la sesión.
Con la disposición por filas del dashboard, Indicadores rinde mejor solo en su fila (Línea propia).

## Personalizar el color de acento

Todo el color sale de los tokens `--sop-*` al principio de `custom.css.dsp`. Para otra marca alcanza con
cambiar `--sop-accent*` (y sus equivalentes en `modern-dark.css.dsp`).

## Limitaciones conocidas

- Los colores que algunas formas fijan inline desde Java pueden quedar claros en modo oscuro; los más comunes están parcheados.
- Si otro plugin ya aporta `iceblue_c/css/fragment/custom.css.dsp`, solo uno de los dos se va a cargar.

## Licencia

GPL-2.0-or-later.
