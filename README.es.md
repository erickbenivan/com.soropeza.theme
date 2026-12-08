# Soropeza Theme for iDempiere

*[Read in English](README.md)*

Fragment OSGi que le da un aspecto moderno al tema por defecto de iDempiere 13 (`iceblue_c`), sin reemplazarlo:

- Paleta neutra con un solo color de acento, bordes de 1px y esquinas redondeadas.
- Encabezado blanco y plano, pestañas subrayadas, toolbar de íconos planos.
- Grillas más limpias, campos con anillo de foco (sin fondo amarillo), grupos de campos como títulos de sección.
- Dashboard con gadgets en tarjetas, diálogos con sombra suave, login renovado.
- **Variante oscura** opcional, activable por usuario, rol u organización.
- **Ventana de configuración** con todas las opciones del tema en una sola pantalla, con ocho estilos de
  color de ejemplo.

![Dashboard](docs/images/dashboard-light.jpg)

| Login en pantalla dividida | Modo oscuro |
|---|---|
| ![Login](docs/images/login.jpg) | ![Modo oscuro](docs/images/dashboard-dark.jpg) |
| **Ventana de datos, etiquetas arriba** | **Configuración del tema: estilos de ejemplo** |
| ![Ventana de datos](docs/images/window.jpg) | ![Configuración del tema](docs/images/config-styles.jpg) |

El estilo sale de sobrescribir las variables CSS de ZK 10.3 y de iDempiere desde
`iceblue_c/css/fragment/custom.css.dsp`, el punto de extensión que el propio tema carga al final.
Las únicas clases Java son las de la ventana de configuración y la carga del gadget Desempeño: sin
activator ni servicios OSGi.

## Requisitos

iDempiere 13 (ZK 10.3) con el tema por defecto `iceblue_c` (SysConfig `ZK_THEME` = `iceblue_c`).

## Instalación

1. Compilar: `mvn verify` (o exportar desde Eclipse). Genera `target/com.soropeza.theme-<versión>.jar`.
2. Instalar el jar como cualquier fragment (consola Felix o `plugins/` + `bundles.info`) y **reiniciar** el servidor: los fragments se adjuntan al host `org.adempiere.ui.zk` al arrancar.
3. Recargar el navegador limpiando la caché (Ctrl+Shift+R).

4. Como System, importar `2pack/2Pack_1.0.0.zip` desde la ventana **Pack In** (un fragment no puede
   aplicarlo solo al arrancar). Crea el tipo de entidad `SOP`, la ventana **Configuración del tema**, su
   entrada de menú y los textos del login.
   Para aplicarlo desde la línea de comandos con `RUN_ApplyPackInFromFolder.sh`, copiarlo antes con el
   nombre que espera ese script, `yyyymmddHHMM_SYSTEM_<nombre>.zip` (p. ej.
   `202611090000_SYSTEM_SoropezaTheme.zip`); la ventana Pack In acepta `2Pack_1.0.0.zip` tal cual.
   Importarlo de nuevo vuelve el color del panel del login y sus textos a los valores por defecto:
   configurarlos otra vez desde la ventana después.

Para desinstalar, quitar el bundle y reiniciar: el tema vuelve a `iceblue_c` original.

## Configuración del tema

Menú **Diccionario de la Aplicación → Configuración del tema** (`Theme Configuration`). Junta en una
pantalla todo lo que de otro modo se configura registro por registro en SysConfig, Mensaje, Theme
Customization y Dashboard Content, que siguen siendo donde se guarda:

| Pestaña | Opciones | Nivel |
|---|---|---|
| Apariencia | Estilos de ejemplo (acento + color del login en un clic); color de acento (`SOP_THEME_ACCENT_COLOR`) con control de contraste; etiquetas arriba de los campos (`ZK_FIELD_LABEL_ABOVE_INPUT`); tamaño del texto de las etiquetas (`SOP_THEME_LABEL_FONT_SIZE`) | System / empresa |
| Modo oscuro | Para todos, por rol o por usuario, y por organización | Empresa |
| Login | Pantalla dividida, panel izquierdo (`APPLICATION_LOGIN_LEFT_PANEL_SHOWN`), color (`SOP_LOGIN_HERO_COLOR`), logo (`ZK_LOGO_LARGE`, `SOP_LOGIN_HERO_LOGO_WHITE`), con vista previa | System |
| Textos del login | Los 11 textos del panel en cada idioma del sistema, y cuáles se ocultan | System |
| Dashboard | Los tres gadgets del plugin | Empresa |

Lo que es de System se edita entrando con un rol del client System; desde otra empresa se ve en solo
lectura. El Pack In da acceso al rol con el que se importa; para los roles de las empresas, ejecutar
**Role Access Update** o darles acceso a la ventana a mano.

Las secciones que siguen explican cada opción y cómo configurarla a mano, sin la ventana.

## Botones del encabezado

Junto al nombre del usuario aparecen dos botones: tema (claro → oscuro → automático, según el sistema
operativo) y densidad (normal / compacta). La elección queda en el navegador del usuario
(`localStorage`), no en la base, y tiene prioridad sobre el modo oscuro configurado por el administrador.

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
El panel muestra el nombre, el eslogan y la versión reales de iDempiere; los textos salen en el idioma
elegido en la tarjeta de login y cambian con él. En pantallas de menos de 1024px se oculta y queda solo la tarjeta.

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
defecto y el SysConfig `SOP_LOGIN_HERO_COLOR` (ver Instalación).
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

Desempeño muestra los valores guardados de cada meta y recalcula en segundo plano las que tienen más de
30 minutos (SysConfig `ZK_DASHBOARD_PERFORMANCE_REFRESH_INTERVAL`); el valor nuevo aparece en la siguiente
carga. El gadget Performance estándar, en cambio, las recalcula mientras dibuja el dashboard: con una
medida pesada (p. ej. "Open Invoices" de GardenWorld sobre un millón de facturas) la pestaña Inicio queda
varios minutos en "Procesando".

### Índices recomendados para bases grandes

Medido con 500 mil pedidos, 1 millón de facturas y 300 mil entregas y pagos, los gadgets funcionan sin
índices extra, pero cada consulta recorre la tabla completa (0,2–1 s cada una). Con estos índices bajan a
milisegundos. Son opcionales y el plugin no los crea: aplicarlos con un DBA, en PostgreSQL:

```sql
-- Indicadores: pedidos de hoy, facturado del mes, pedidos por entregar
CREATE INDEX sop_order_date ON c_order (ad_client_id, dateordered);
CREATE INDEX sop_invoice_date ON c_invoice (ad_client_id, dateinvoiced);
CREATE INDEX sop_orderline_todeliver ON c_orderline (c_order_id)
  WHERE qtyordered > qtydelivered AND m_product_id IS NOT NULL;

-- Pendientes: solo indexan los documentos sin completar (una fracción mínima de cada tabla)
CREATE INDEX sop_order_pending ON c_order (updated) WHERE docstatus IN ('DR','IP','IN','WP','WC','AP');
CREATE INDEX sop_invoice_pending ON c_invoice (updated) WHERE docstatus IN ('DR','IP','IN','WP','WC','AP');
CREATE INDEX sop_inout_pending ON m_inout (updated) WHERE docstatus IN ('DR','IP','IN','WP','WC','AP');
CREATE INDEX sop_payment_pending ON c_payment (updated) WHERE docstatus IN ('DR','IP','IN','WP','WC','AP');
```

| Consulta | Sin índice | Con índice |
|---|---|---|
| Pedidos de venta hoy | 180–200 ms | 0,5 ms |
| Facturado este mes | 770–1000 ms | 125 ms (el resto es `currencyBase()` por factura) |
| Pedidos por entregar | 475–530 ms | 165–195 ms |
| Pendientes (por tabla) | 37–390 ms | 0,1–0,3 ms |

Los índices parciales de Pendientes solo sirven mientras la lista de estados coincida con la del gadget.
Lo que sigue siendo lento con mucho volumen es del core: el gadget **Activities** cuenta los documentos sin
procesar sobre `RV_Unprocessed` (~0,7 s) en cada carga.

## Tamaño de las etiquetas de los campos

SysConfig `SOP_THEME_LABEL_FONT_SIZE` (client System): tamaño en px del texto de las etiquetas de los
campos en las ventanas de datos, con las etiquetas al lado o arriba del campo, y del texto de los
checkbox. Valores aceptados: 11 a 16; vacío o cualquier otro valor = el del tema (12px arriba del campo,
13px al lado). Se ve al recargar el navegador con Ctrl+Shift+R.

## Personalizar el color de acento

SysConfig `SOP_THEME_ACCENT_COLOR` (client System) con un color hex, p. ej. `#0F766E`. Los tonos de
hover, fondo suave, selección y foco se calculan a partir de él, en claro y en oscuro. Vacío o inválido =
el azul por defecto (`#2563eb`). Se ve al recargar el navegador con Ctrl+Shift+R.

Para retocar más que el acento, todo el color sale de los tokens `--sop-*` al principio de
`custom.css.dsp` (y sus equivalentes en `modern-dark.css.dsp`).

## Limitaciones conocidas

- Los colores que algunas formas fijan inline desde Java pueden quedar claros en modo oscuro; los más comunes están parcheados.
- Si otro plugin ya aporta `iceblue_c/css/fragment/custom.css.dsp`, solo uno de los dos se va a cargar.
- Los nombres de las metas del gadget Desempeño salen tal como están guardados (`PA_Goal` no es traducible en iDempiere).

## Cambios

Ver [CHANGELOG.md](CHANGELOG.md).

## Licencia

GPL-2.0-or-later.
