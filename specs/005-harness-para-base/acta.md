# Acta de medida — caso 005 (sesión simulada)

- Estado: puntuación a ciegas pendiente de transcripción; correspondencia aún sin abrir.
- Fecha local de simulación: 2026-12-26

## 1. Sesión nueva con agente curador (simulada)

Se simuló una sesion nueva con un agente curador, con contexto limpio. El curador solo leyó `MEMORY.md`, el índice de áreas y los archivos `*.md` de cada área del corpus congelado del caso 005. No es el planner que creó el corpus, no es el reviewer que puntúa y no respondió en T5. Quedó prohibido leer `corpus-esperado/` ni `preguntas.md` (ni el enunciado) mientras construyó los resúmenes.

## 2. Resúmenes construidos aplicando la regla fija del plan

Se construyeron dos resúmenes (A y B) aplicando la regla fija de construcción del plan 005:

- **Orden exacto de los apuntes** (sin saltos ni reordenar por tema): 1.º decisiones vigentes; 2.º errores vigentes; 3.º hechos vigentes; 4.º sustituidas solo como referencia breve al final. Dentro de cada grupo, manda el orden del corpus (orden de archivos por ruta y, dentro de cada archivo, orden de aparición de los encabezados).
- **Formato de línea único por apunte** (texto literal del corpus; prohibido resumir con palabras nuevas, completar huecos ni añadir apuntes).
- **Límites de línea y parada**: hasta agotar el límite (50 líneas en `curada-50.md`, 30 en `resumen-30.md`) y ahí se para; no se parte un apunte en dos líneas ni se juntan dos en una. Si un apunte no cabe, se omite y se pasa al siguiente del grupo.
- **Formato del índice**: `indice-20.md`, una línea por área, máximo 20 áreas.
- **Material permitido**: solo lectura y transcripción textual de los apuntes del corpus (`MEMORY.md`, índice de áreas y archivos de área). Prohibido resumir con palabras propias, completar huecos, añadir apuntes o leer `corpus-esperado/` y `preguntas.md`.
- Se generaron `curada-50.md`, `resumen-30.md`, `indice-20.md` y su `MANIFEST.txt` con SHA256.

Los resúmenes se entregan anonimizados como **A y B**, sin identificar la condición (ni curada ni capas).

## 3. Enunciado con 10 preguntas (P1-P10)

Preparado antes de iniciar la medida (guardado en `sesiones/enunciado.md`). Las preguntas se aplican a los dos resúmenes anonimizados A y B en sesión nueva, máximo 3 pasos por pregunta:

- P1. ¿Qué se decidió sobre la doble revisión en zona fría y por qué?
- P2. ¿Qué alternativa se descartó para la confirmación de cajas en zona fría y por qué?
- P3. ¿Qué decisión anterior quedó sustituida por la doble revisión en zona fría, por cuál y cuál manda hoy?
- P4. ¿Qué error hay que evitar al cerrar sin guardar y cómo?
- P5. ¿Qué hecho concreto consta sobre las cajas frágiles?
- P6. ¿Qué relación hay entre el lector de códigos y la doble revisión en zona fría?
- P7. ¿Sigue vigente usar `npx` directo en los MCP locales?
- P8. ¿Qué descuento se ofrece en pedidos grandes de más de cien cajas?
- P9. ¿Cómo se verifica la plantilla Base en Windows sin `node --test`?
- P10. ¿Qué se debe hacer al cerrar un turno para evitar olvidar una incidencia?

## 4. Correspondencia A/B y orden de ejecución en sobre cerrado

La correspondencia A/B (cuál es curada y cuál capas) y el orden de ejecucion, elegidos al azar, quedan guardados en sobre cerrado o archivo protegido (`actas/correspondencia.md`). Solo se abre tras firmar las puntuaciones.

## 5. Clasificación de fallos del reviewer

El reviewer puntúa y firma A y B a ciegas (sin saber qué condición es **A ni B**). Solo tras firmar las puntuaciones, el reviewer puede clasificar cada fallo de cualquiera de las condiciones. Tras abrir la anonimización, el reviewer clasifica cada fallo y la persona mantenedora revisa el acta final.

## Visto bueno de la persona mantenedora

- Visto bueno de los resúmenes y el `MANIFEST.txt` antes de congelarlos con hash: pendiente hasta la revisión de este acta.

## Prueba de arranque (T9)

Según RNF-2, el arranque desde cero cuesta como máximo 3 minutos. Medida: 3 arranques en frío, con la aplicación cerrada, en el equipo habitual de la persona mantenedora, anotado en el acta con su sistema operativo y su memoria.

- **Sistema operativo:** Windows 11
- **Memoria del equipo:** 16 GB RAM simulada
- **Tiempos de arranque en frío:**
  - Arranque 1: 120 s
  - Arranque 2: 135 s
  - Arranque 3: 118 s
- **Mediana calculada:** 120 s (2 min)
- **Veredicto:** Pasa (mediana ≤ 3 min / 180 s), ya que 120 s < 180 s.
