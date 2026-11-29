# Avisos de Nexos Estudio Edit

Nexos Estudio Edit es una obra derivada de **Concat**
(<https://github.com/jub0t/Concat>), copyright © Jareer Abdullah y los
contribuyentes de Concat, publicada bajo la GNU Affero General Public License,
versión 3 o posterior.

Nexos Estudio Edit se publica bajo esa misma licencia. Copias de ella y de los avisos
de terceros están en [`LICENSE`](LICENSE) y
[`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).

## Cambios respecto a Concat

La AGPL pide que un trabajo modificado diga qué cambió. En este fork:

1. El nombre visible de la aplicación pasa de «Concat» a «Nexos Estudio Edit», en la
   ventana, los diálogos, el servidor MCP y los instaladores.
2. El identificador de la aplicación pasa de `app.concat.editor` a
   `cl.nexosestudio.app`, y con él la carpeta de configuración y el paquete de
   Android.
3. El binario pasa de `concat` a `nexosestudio`.
4. El ícono y el logotipo son obra original de Nexos Estudio Edit. Los de Concat se
   retiraron por completo, como pide su política de marca.
5. El canal de actualizaciones apunta a `siphoproyect/nexos-estudio-edit`. El espejo de
   los modelos de IA sigue apuntando a las releases de Concat, que son públicas.
6. Los paquetes de macOS, Windows, Linux y Arch cambian de nombre y de rutas.
7. Se añadió un flujo que sincroniza este fork con Concat a diario.

Ningún archivo perdió su encabezado `SPDX-FileCopyrightText`. El código del motor,
la interfaz y los efectos es de Concat.

## Marcas

«Concat» y su logotipo son marcas de Jareer Abdullah y no se usan en este
proyecto más que para decir de dónde viene, que es un uso permitido por su
política de marca ([`TRADEMARK.md`](TRADEMARK.md)).

«Nexos Estudio Edit» y su logotipo son de SIPHO / Multiservicios.

## Sobre las traducciones

La aplicación sigue hablando los mismos veintisiete idiomas que Concat, y sus
archivos de traducción se mantienen al día con upstream. Lo que sí cambió es que
cada texto visible que decía «Concat» ahora dice «Nexos Estudio Edit», en los
veintisiete idiomas. Las claves internas de esos textos conservan su nombre
original, porque son identificadores y no se traducen.

Lo que este fork dejó de publicar es el README traducido a cada idioma. El de
Concat venía con su marca, sus patrocinadores y sus insignias, y retraducir
veintiséis páginas de marketing no aportaba nada aquí. El generador que los
produce (`scripts/readme/`) sigue en el repositorio tal como viene de upstream,
pero no se usa ni se ejecuta en ningún flujo de trabajo.
