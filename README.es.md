# Soropeza Theme para iDempiere

*[Read in English](README.md)*

Un aspecto moderno para iDempiere 13: un color de acento, modo oscuro opcional, una pantalla de login
con tu marca y gadgets para el dashboard. Todo se configura desde una sola pantalla, sin CSS ni SQL.

![Dashboard](docs/images/dashboard-light.jpg)

| Login en pantalla dividida | Modo oscuro |
|---|---|
| ![Login](docs/images/login.jpg) | ![Modo oscuro](docs/images/dashboard-dark.jpg) |
| **Ventana de datos, etiquetas arriba de los campos** | **Configuración del tema: estilos de ejemplo** |
| ![Ventana de datos](docs/images/window.jpg) | ![Configuración del tema](docs/images/config-styles.jpg) |

## Por qué este tema

- **Conserva el tema por defecto.** Se apoya sobre `iceblue_c` en lugar de reemplazarlo, así que las
  correcciones del core siguen llegando.
- **Tus colores, no una paleta fija.** Elegís cualquier color de acento y los demás tonos se derivan
  solos, con un control de legibilidad (contraste WCAG).
- **Más que colores.** Modo oscuro por usuario o rol, tu marca en el login y gadgets de dashboard que
  siguen rápidos con millones de documentos.

## Requisitos

iDempiere 13 con el tema por defecto `iceblue_c`.

## Instalación

1. Descargar el `.jar` y `2Pack_1.0.0.zip` del
   [último release](https://github.com/sergioropeza/com.soropeza.theme/releases/latest).
2. Copiar el jar a la carpeta `plugins/` del servidor (o instalarlo desde la consola Felix) y
   **reiniciar** el servidor.
3. Entrar como **System** e importar `2Pack_1.0.0.zip` desde la ventana **Pack In** (Importar un paquete).
4. Recargar el navegador con **Ctrl+Shift+R**.

Para desinstalar, primero apagar el modo oscuro, el login dividido y los gadgets en Configuración del
tema y guardar (apuntan a archivos del jar). Después quitar el jar y reiniciar: iDempiere vuelve a su
aspecto estándar.

## Configuración

Abrir **Diccionario de la Aplicación → Configuración del tema**. Nada cambia hasta pulsar **Guardar**.

| Pestaña | Qué se puede hacer |
|---|---|
| **Apariencia** | Elegir uno de los ocho estilos de ejemplo o tu propio color de acento; etiquetas arriba de los campos; tamaño de las etiquetas. |
| **Modo oscuro** | Activar el modo oscuro para todos, para un rol o para un usuario. |
| **Login** | Login en pantalla dividida con tu color y tu logo, con vista previa. |
| **Textos del login** | Los textos del panel del login, en cada idioma, u ocultarlos. |
| **Dashboard** | Activar los gadgets Indicadores, Pendientes y Desempeño. |

Algunas opciones son del client System y valen para todas las empresas: para cambiarlas, abrir la
ventana con un rol de System. Para darles acceso a la ventana a otros roles, ejecutar **Role Access
Update**.

**Cada usuario** puede cambiar entre claro, oscuro y automático, y entre densidad normal y compacta, con
los dos botones junto a su nombre.

## Para tener en cuenta

- Los cambios de color se ven al recargar el navegador (Ctrl+Shift+R); el modo oscuro y los gadgets, al
  volver a iniciar sesión.
- Importar el 2Pack de nuevo vuelve el color y los textos del login a los valores por defecto:
  configurarlos otra vez desde la ventana.
- Algunas ventanas pintan sus propios colores y pueden quedar claras en modo oscuro.
- Si otro plugin también trae `iceblue_c/css/fragment/custom.css.dsp`, solo se carga uno de los dos.

## Más información

- [Guía técnica](docs/TECHNICAL.es.md): dónde se guarda cada opción, configuración manual, índices
  para bases grandes.
- [Changelog](CHANGELOG.md)
- Licencia: GPL-2.0-or-later.
