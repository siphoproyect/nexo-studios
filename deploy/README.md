# Nexos Estudio Edit en el servidor

Deja el motor corriendo sin ventana, para que un agente de IA edite y exporte
video solo.

## Levantarlo

```sh
git clone https://github.com/siphoproyect/nexos-estudio-edit.git
cd nexos-estudio-edit
NEXOS_TRABAJO=/ruta/a/tus/videos docker compose -f deploy/docker-compose.yml up -d --build
```

La imagen instala el `.deb` que genera el CI de este repositorio, así que **necesita
que exista al menos una release**. Mientras no la haya, pásale el paquete a mano:

```sh
docker compose -f deploy/docker-compose.yml build \
  --build-arg DEB_URL=https://.../NexosEstudio-0.2.13-linux-x86_64.deb
```

## Conectarle un agente

El servidor MCP habla por stdin/stdout:

```sh
claude mcp add nexosestudio -- docker exec -i nexosestudio nexosestudio --mcp headless
```

En n8n o en cualquier script, el mismo comando sirve como proceso hijo.

## Carpetas

| Dentro | Fuera | Para qué |
|---|---|---|
| `/trabajo` | `$NEXOS_TRABAJO` | Material de entrada, proyectos y exportaciones |
| `/home/nexo/.local/share` | volumen `nexo-datos` | Modelos de IA, se bajan una vez |
| `/home/nexo/.config` | volumen `nexo-config` | Configuración |

`CONCAT_MCP_ROOTS` limita dónde puede escribir el agente. Por defecto, solo
`/trabajo`.

## Ojo

- El contenedor corre como usuario sin privilegios (`nexo`, uid 10001). Las
  carpetas que montes tienen que ser escribibles por ese uid.
- El render usa todos los núcleos que le des. El límite de memoria está en 6 GB;
  súbelo si exportas 4K.
- Sin GPU el render va por CPU y es más lento. Para usar la GPU hay que montar
  `/dev/dri` y añadir el grupo `video`.
- Las variables de entorno del motor siguen llamándose `CONCAT_*`. Se dejaron así
  a propósito: renombrarlas provocaría conflictos en cada sincronización con el
  repositorio original.
