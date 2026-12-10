# Soropeza Theme: guía técnica

*[Read in English](TECHNICAL.md)*

Para administradores y desarrolladores. El usuario final solo necesita el [README](../README.es.md): todas
las opciones de abajo se configuran desde la ventana **Configuración del tema**. Esta guía explica dónde
se guarda cada opción y cómo configurarla a mano.

- [Cómo funciona](#cómo-funciona)
- [Compilación e instalación](#compilación-e-instalación)
- [Ventana Configuración del tema](#ventana-configuración-del-tema)
- [Color de acento](#color-de-acento)
- [Modo oscuro](#modo-oscuro)
- [Botones del encabezado](#botones-del-encabezado)
- [Login en pantalla dividida](#login-en-pantalla-dividida)
- [Ventanas de datos](#ventanas-de-datos)
- [Gadgets del dashboard](#gadgets-del-dashboard)
- [Índices recomendados para bases grandes](#índices-recomendados-para-bases-grandes)
- [Comparación con otros temas](#comparación-con-otros-temas)

## Cómo funciona

El plugin es un fragment OSGi de `org.adempiere.ui.zk`. Se apoya sobre el tema por defecto `iceblue_c` en
lugar de reemplazarlo: los estilos redefinen las variables CSS de ZK 10.3 y de iDempiere desde
`iceblue_c/css/fragment/custom.css.dsp`, el punto de extensión que el tema estándar carga al final. La
variante oscura es `/css/modern-dark.css.dsp`, y los botones del encabezado vienen de
`js/sop/theme-toggle.js`.

Las únicas clases Java son la ventana de configuración y el cargador del gadget Desempeño: sin activator
ni servicios OSGi. Todos los colores salen de los tokens `--sop-*` al principio de `custom.css.dsp` (y sus
equivalentes en `modern-dark.css.dsp`).

## Compilación e instalación

1. Compilar: `mvn verify` (Maven 3.9 o posterior, o exportar desde Eclipse). Genera
   `target/com.soropeza.theme-<versión>.jar`.
2. Instalar el jar como cualquier fragment (consola Felix, o `plugins/` + `bundles.info`) y **reiniciar**
   el servidor: los fragments se adjuntan al host `org.adempiere.ui.zk` al arrancar.
3. Recargar el navegador limpiando la caché (Ctrl+Shift+R).
4. Como System, importar `2pack/2Pack_1.0.0.zip` desde la ventana **Pack In** (un fragment no puede
   aplicarlo solo al arrancar). Crea el tipo de entidad `SOP`, la ventana **Configuración del tema**, su
   entrada de menú, los 11 textos del login (inglés + `es_CO`) y el SysConfig `SOP_LOGIN_HERO_COLOR`.

**Línea de comandos:** `RUN_ApplyPackInFromFolder.sh` solo aplica zips con nombre
`yyyymmddHHMM_<ValorDelClient>_<descripción>.zip`, así que hay que copiar antes el 2Pack con un nombre como
`202611090000_SYSTEM_SoropezaTheme.zip`. La ventana Pack In acepta `2Pack_1.0.0.zip` tal cual.

**Reimportar** el 2Pack vuelve el color del panel del login y sus textos a los valores por defecto, porque
el paquete los trae. Configurarlos otra vez desde la ventana después.

**Desinstalar:** primero apagar en Configuración del tema todo lo que apunta a archivos del bundle, y
guardar: el modo oscuro en todos los alcances (Theme Customization guarda `/css/modern-dark.css.dsp`),
el login dividido (el detalle `zul/login/login.zul` → `modern-login.zul`) y los tres gadgets (su
`ZulFilePath` está dentro del bundle). Después quitar el bundle y reiniciar. El tema vuelve a
`iceblue_c` original; la ventana, los mensajes y los registros restantes quedan en la base.

## Ventana Configuración del tema

Menú **Diccionario de la Aplicación → Configuración del tema**. Escribe en los lugares estándar, que
siguen siendo donde se guarda cada opción:

| Pestaña | Opciones | Se guarda en | Nivel |
|---|---|---|---|
| Apariencia | Estilos de ejemplo, color de acento con control de contraste, etiquetas arriba de los campos, tamaño de las etiquetas | SysConfig `SOP_THEME_ACCENT_COLOR`, `ZK_FIELD_LABEL_ABOVE_INPUT`, `SOP_THEME_LABEL_FONT_SIZE` | System / empresa |
| Modo oscuro | Para todos, por rol o por usuario, y por organización | Theme Customization (`AD_UserDef_Theme`) | Empresa |
| Login | Pantalla dividida, panel izquierdo, color, logo, con vista previa | Theme Customization; SysConfig `APPLICATION_LOGIN_LEFT_PANEL_SHOWN`, `SOP_LOGIN_HERO_COLOR`, `ZK_LOGO_LARGE`, `SOP_LOGIN_HERO_LOGO_WHITE` | System |
| Textos del login | Los 11 textos del panel en cada idioma del sistema, y cuáles se ocultan | Mensaje (`AD_Message` y sus traducciones) | System |
| Dashboard | Los tres gadgets del plugin | Dashboard Content (`PA_DashboardContent`) | Empresa |

Lo que es de System se edita con un rol del client System; desde otra empresa se ve en solo lectura. Al
guardar solo se escribe lo que cambió. El Pack In da acceso al rol con el que se importa; para los roles
de las empresas, ejecutar **Role Access Update** o darles acceso a la ventana a mano.

## Color de acento

SysConfig `SOP_THEME_ACCENT_COLOR` (client System) con un color hexadecimal, p. ej. `#0F766E`. Los tonos
de hover, fondo suave, selección y foco se calculan a partir de él, en modo claro y oscuro. Vacío o
inválido = el azul por defecto (`#2563eb`). Se ve al recargar el navegador.

## Modo oscuro

Menú **Diccionario de la Aplicación → Theme Customization** (ventana `User defined Theme`, tabla
`AD_UserDef_Theme`), registro nuevo:

| Campo | Valor |
|---|---|
| Nombre | cualquiera, p. ej. `Modo oscuro` |
| Tema | `iceblue_c` |
| Hoja de estilo | `/css/modern-dark.css.dsp` |
| Usuario / Rol | a quién se aplica (vacío = a todos) |
| Organización | `*`, salvo que se quiera limitar a una organización |

Se aplica al siguiente inicio de sesión. Si a un usuario le corresponden varios registros, se aplica solo
el más específico (usuario, después rol, después organización). La pantalla de login queda clara.

## Botones del encabezado

Dos botones junto al nombre del usuario: tema (claro → oscuro → automático, según el sistema operativo) y
densidad (normal / compacta). La elección queda en el navegador del usuario (`localStorage`), no en la
base, y tiene prioridad sobre el modo oscuro configurado por el administrador.

## Login en pantalla dividida

La tarjeta de login siempre se rediseña. Para agregar a mano el panel de marca a su izquierda, entrar como
**System** y crear un registro de **Theme Customization** en el client System:

| Campo | Valor |
|---|---|
| Nombre | `Login moderno` |
| Tema | `iceblue_c` |
| Usuario / Rol | vacíos |
| Organización | `*` |

con una línea de detalle (pestaña **Theme Customization Detail**):

| Valor actual | Valor nuevo |
|---|---|
| `zul/login/login.zul` | `zul/login/modern-login.zul` |

Después ejecutar **Reinicia Cache**: iDempiere guarda en caché que el login no tenía personalización. El
panel muestra el nombre, subtítulo y versión reales de iDempiere; sus textos siguen el idioma elegido en la
tarjeta de login y cambian con él. En pantallas de menos de 1024px se oculta y queda solo la tarjeta.

**Ocultarlo:** desactivar el registro "Login moderno", o usar el SysConfig estándar
`APPLICATION_LOGIN_LEFT_PANEL_SHOWN` (`Y` visible, `H` colapsado, `I` oculto).

**Textos:** cada texto es un mensaje de la ventana **Mensaje** (`AD_Message`), traducible desde su pestaña
Traducción. Si el mensaje no existe se usa el texto por defecto; si su texto es `-`, ese elemento se
oculta. Una tarjeta con título y texto en `-` no se muestra; si son las tres, desaparece la fila.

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

**Logo y color (SysConfig, client System):**

| SysConfig | Uso |
|---|---|
| `ZK_LOGO_LARGE` | Estándar de iDempiere: logo grande (URL o ruta `~./`). Se muestra entero: en sus colores sobre un recuadro blanco, o en blanco sin recuadro. |
| `SOP_LOGIN_HERO_LOGO_WHITE` | `Y`/`N`: pintar el logo de blanco. Por defecto `Y` con el logo de iDempiere y `N` con uno propio. Usar `Y` solo con un PNG/SVG transparente: un fondo opaco queda como un cuadrado blanco. |
| `SOP_LOGIN_HERO_COLOR` | Color base del panel en hexadecimal, p. ej. `#0F766E`. Por defecto `#1E40AF`. |

Los textos y SysConfig del panel se leen directo de la base en cada carga de la página de login: los
cambios se ven al recargar, sin Reinicia Cache.

## Ventanas de datos

El tema está pensado para etiquetas **arriba** de cada campo, una opción nativa de iDempiere: SysConfig
`ZK_FIELD_LABEL_ABOVE_INPUT` = `Y` (a nivel empresa, así cada empresa decide). Con ella:

- campos de 32px, etiquetas chicas en gris y más aire entre filas;
- los grupos de campos (`AD_FieldGroup`, tipo Collapse) se ven como tarjetas colapsables;
- la barra de herramientas se separa en grupos y **Guardar** se resalta cuando hay cambios sin guardar;
- las grillas tienen encabezados discretos y una marca en la fila seleccionada.

Sin el SysConfig, las ventanas mantienen la etiqueta a la izquierda y el resto del estilo igual se aplica.

**Tamaño de las etiquetas:** SysConfig `SOP_THEME_LABEL_FONT_SIZE` (client System), el tamaño en px del
texto de las etiquetas en las ventanas de datos, al lado o arriba del campo, y del texto de los campos
checkbox. Valores aceptados: 11 a 16; vacío o cualquier otro valor = el del tema (12px arriba del campo,
13px al lado).

## Gadgets del dashboard

Se dan de alta en la ventana **Dashboard Content** (por empresa, rol o usuario) con el campo **Zul File
Path**, o se activan desde la pestaña Dashboard de Configuración del tema:

| Gadget | Zul File Path | Muestra |
|---|---|---|
| Indicadores | `/zul/sop/kpi.zul` | Pedidos de venta de hoy (vs. ayer), facturado en el mes en la moneda contable (vs. los mismos días del mes anterior), pedidos completados con líneas por entregar y actividades de workflow pendientes. Las tres primeras tarjetas abren los registros. |
| Pendientes | `/zul/sop/pending.zul` | Últimos documentos sin completar (borrador, en proceso, inválido, en espera, aprobado). Pedidos, facturas, entregas y pagos con tercero e importe, más cualquier otra tabla de documentos a través de `RV_Unprocessed`. Un clic abre el documento. |
| Desempeño | `/zul/sop/performance.zul` | Las mismas metas que el gadget estándar Performance (`MGoal`), como barras de progreso en lugar de medidores. Un clic abre el detalle. |

Todos respetan el acceso a datos del rol y se muestran en español o inglés según el idioma de la sesión.
Con el dashboard en filas, Indicadores queda mejor solo en su fila (Line propia).

Desempeño muestra el valor guardado de cada meta y recalcula en segundo plano las que tienen más de 30
minutos (SysConfig `ZK_DASHBOARD_PERFORMANCE_REFRESH_INTERVAL`); el valor nuevo se ve en la siguiente
carga. El gadget estándar Performance, en cambio, las recalcula mientras dibuja el dashboard: con una
medida pesada (p. ej. "Open Invoices" de GardenWorld sobre un millón de facturas) la pestaña Inicio queda
en "Procesando" durante minutos. Los nombres de las metas se muestran tal como están guardados, porque
`PA_Goal` no es traducible en iDempiere.

## Índices recomendados para bases grandes

Medido con 500 mil pedidos, 1 millón de facturas y 300 mil entregas y pagos: los gadgets funcionan sin
índices extra, pero cada consulta recorre su tabla entera (0,2–1 s cada una). Con estos índices bajan a
milisegundos. Son opcionales y el plugin no los crea: que los aplique un DBA, en PostgreSQL:

```sql
-- Indicadores: pedidos de hoy, facturado en el mes, pedidos por entregar
CREATE INDEX sop_order_date ON c_order (ad_client_id, dateordered);
CREATE INDEX sop_invoice_date ON c_invoice (ad_client_id, dateinvoiced);
CREATE INDEX sop_orderline_todeliver ON c_orderline (c_order_id)
  WHERE qtyordered > qtydelivered AND m_product_id IS NOT NULL;

-- Pendientes: solo se indexan los documentos sin completar (una parte mínima de cada tabla)
CREATE INDEX sop_order_pending ON c_order (updated) WHERE docstatus IN ('DR','IP','IN','WP','WC','AP');
CREATE INDEX sop_invoice_pending ON c_invoice (updated) WHERE docstatus IN ('DR','IP','IN','WP','WC','AP');
CREATE INDEX sop_inout_pending ON m_inout (updated) WHERE docstatus IN ('DR','IP','IN','WP','WC','AP');
CREATE INDEX sop_payment_pending ON c_payment (updated) WHERE docstatus IN ('DR','IP','IN','WP','WC','AP');
```

| Consulta | Sin índice | Con índice |
|---|---|---|
| Pedidos de venta de hoy | 180–200 ms | 0,5 ms |
| Facturado en el mes | 770–1000 ms | 125 ms (el resto es `currencyBase()` por factura) |
| Pedidos por entregar | 475–530 ms | 165–195 ms |
| Pendientes (por tabla) | 37–390 ms | 0,1–0,3 ms |

Los índices parciales de Pendientes solo sirven mientras su lista de estados coincida con la del gadget.
Lo que sigue lento con muchos datos es del core: el gadget **Actividades** cuenta los documentos sin
procesar sobre `RV_Unprocessed` (~0,7 s) en cada carga.

## Comparación con otros temas

La mayoría de los plugins de temas traen un tema completo (o un conjunto de variantes de color fijas, como
el [Theme Pack](https://wiki.idempiere.org/en/Plugin:_Theme_Pack) de la comunidad) que reemplaza al tema
por defecto mediante `ZK_THEME`. Este plugin, en cambio, se apoya sobre el `iceblue_c` por defecto, así que
las correcciones del core a ese tema siguen llegando, y va más allá de los colores:

- cualquier color de acento, con los tonos de hover, selección y foco derivados de él, y control de
  contraste WCAG;
- modo oscuro asignado por el administrador (todos, rol, usuario, organización), más un botón por usuario;
- login en pantalla dividida con el panel de tu marca, textos por idioma y logo;
- tres gadgets de dashboard (indicadores, documentos pendientes, metas) probados en una base con millones
  de documentos;
- todo configurable desde una sola ventana, guardado en los lugares estándar (SysConfig, Mensaje, Theme
  Customization, Dashboard Content).
