# Comentario de ramas <KEY>-<n>

BORRAR ANTES DE ENVIAR

Este bloque es para quien redacta. No lo publiques. Es un borrador: lo pega el usuario en la tarea del tracker y en el chat del equipo, el agente no publica ni envía nada. Pon el hash real de cada rama, el resultado real de los tests y el de Sonar local. Si Sonar no corrió, dilo en vez de escribir "OK". Las ramas del par `-main` van solo cuando aplica una sincronización a producción.

## Comentario de ramas

Hola @<revisor>,

Junto con saludar, queda para revisión <KEY>-<n>, <descripción corta>.

<qué cambió y qué no cambia>

Ramas en <plataforma>/<repo>:
- Validación en dev: feat/<KEY>-<n>-<slug>, base develop. Hash <sha>.
- Sincronización de producción: feat/<KEY>-<n>-<slug>-main, base main. Hash <sha>.

Tests: <resultado real>. Sonar local: <resultado real | no corrió: motivo>.

Qué validar, <pantalla o flujo>:
- <caso 1>
- <caso 2>

Cualquier duda, quedo atento.

CC: @<persona 1> @<persona 2>

## Texto para el grupo del equipo

Buen día. Dejé para revisión <KEY>-<n>, <descripción corta>. Ramas: feat/<KEY>-<n>-<slug> (hash <sha>) y, si aplica, feat/<KEY>-<n>-<slug>-main (hash <sha>). El detalle y qué validar quedaron en el comentario de la tarea.
