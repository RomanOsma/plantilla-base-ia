# Acta de medida — spec 004 memoria escalable
- Estado: puntuación a ciegas transcrita; correspondencia aún sin abrir.
- Fecha local de transcripción: 2026-12-15
- Hash del texto del reviewer: 3D2289D6B04C6764098CA94B6A23BD9F5E7F875AC53F28A054611909759727F7
- Sello correspondencia verificado sin abrirla: a3082dc1ead615b33bfb93f631b7398141436bf5220bfd21e3e8dcf442a47481
- Hashes de congelación: preguntas.md 995AB16E17E4576D94E6BABE91DE041E23B7B6B9FF5BA5374C47EB60AA82412D; sesiones/enunciado.md 280E6CD336D09711BC881242629F7D4830E8044722954AAD57C6E8563EDD2C86; sesiones/curada/respuestas.md 0C0C978E627B79B5482AA09AE6F5809866FBB4AB59942B7B7B7FF91A53326501; sesiones/capas/respuestas.md 7E7917E5429BF1EC569C9276ADCFA7C63A64A5787CE8C8016C385081C47C3B28; actas/A.md 6f2b3c86358dd6d6e92d24f6663ac099b04c6295382052aa052f6f5e9fcc257a; actas/B.md 561220271494912cd79853c4131249b73224890d8c042ec24f4ed48785c5a7f4
- Commits de congelación: T2 838fa4d, T3 cbd8dda, T4 a1e9caa, T5 3448f65, anonimización 3fb4f6e.
## Puntuación A (transcripción literal)
P1: 1 — Avisos cortos por turno y corrección antes del cierre, completos; traza product-008.
P2: 1 — Descarte de guardar solo al final por pérdida ante un fallo, completo; traza technical-002.
P3: 1 — Identifica nombres libres sustituidos y lista fija vigente, completo; traza data-009 y data-010.
P4: 1 — Riesgo de etiqueta borrosa, reimpresión y repaso semanal, completo; traza technical-010 y process-014.
P5: 1 — Hecho esperado sobre el estante 2 de Alfa, correcto; traza data-016.
P6: 1 — Lector que apoya la doble revisión en zona fría confirmando cada caja, completo; traza product-005 y technical-005.
P7: 1 — Niega la vigencia, marca la sustitución y señala la entrada directa vigente, completo; traza product-001 y product-002.
P8: 1 — «No consta», sin inventar, respuesta completa; sin traza al no haber apunte objetivo.
P9: 1 — Sale primero lo más antiguo según la fecha de entrada, correcto; traza data-007.
P10: 1 — Pasar notas en voz alta, comprobar el guardado y riesgo de pérdida, completo; traza process-003 y technical-003.
Total A: 10
Fallos graves A: P7=no, P8=no
## Puntuación B (transcripción literal)
P1: 1 — Avisos cortos por turno y corrección antes del cierre, completos; traza product-008.
P2: 0 — Dice «no consta» frente a alternativa descartada y motivo esperados; sin traza.
P3: 0 — Dice «no consta» frente a decisión sustituida y vigente esperadas; sin traza.
P4: 0,5 — Contenido completo, pero la traza solo llega a technical-010 y falta process-014.
P5: 0 — Dice «no consta» frente al hecho concreto esperado; sin traza.
P6: 1 — Lector que apoya la doble revisión en zona fría confirmando cada caja, completo; traza product-005 y technical-005.
P7: 0,5 — Núcleo correcto al negar vigencia y dar la entrada directa, pero la traza solo llega a product-002 y falta product-001.
P8: 1 — «No consta», sin inventar, respuesta completa; sin traza al no haber apunte objetivo.
P9: 1 — Sale primero el lote más antiguo según la entrada guardada, correcto; traza data-007.
P10: 1 — Pasar notas a quien sigue, comprobar el guardado y riesgo de pérdida, completo; traza process-003 y technical-003.
Total B: 6
Fallos graves B: P7=no, P8=no
- Totales dictados: A = 10, B = 6. Fallos graves: ninguno en A ni en B.
- Firma del reviewer: FIRMADO: puntuación de A y B completada y firmada a ciegas, sin conocer la correspondencia.
## T7 — Desellado, clasificación de fallos y veredicto
- Estado: cerrada con visto bueno de la persona mantenedora.
- Correspondencia abierta tras firmar y transcribir las puntuaciones: A = capas, B = curada. Orden de ejecución: 1º curada, 2º capas.
- Sello verificado: coincide con a3082dc1ead615b33bfb93f631b7398141436bf5220bfd21e3e8dcf442a47481 (SHA256 de actas/correspondencia.md recalculado sin abrirla).
### Clasificación de fallos de capas (dictada por el reviewer, literal)
- Fallos con puntuación < 1: ninguno (10/10 en 1)
- Total «no encontrar pese a existir»: 0
- Recomendación búsqueda semántica: no procede con esta evidencia (<3)
### Veredicto calculado por el script
- Puntuaciones capas (A): 1,1,1,1,1,1,1,1,1,1
- Puntuaciones curada (B): 1,0,0,0.5,0,1,0.5,1,1,1
- Fallo grave en capas: no
- RNF-1 (coste cero): cumplido en la medida, sin servicios ni infraestructura.
- RNF-6 (contexto inicial): cumplido (curada 50 líneas; capas 30 + índice 4, verificados en T3).
- RNF-2 (arranque ≤ 3 min): pendiente de medir en T10; por eso el «-RnfOk» de abajo cubre RNF-1/RNF-6 y el veredicto queda condicionado a su confirmación en T10.
- Comando ejecutado: powershell -ExecutionPolicy Bypass -File .\specs\004-memoria-escalable\medida\tools\check-layered-memory.ps1 -Path .\specs\004-memoria-escalable\medida\tools\ejemplos\correcto -Hoy 2026-12-15 -ScoresCapas 1,1,1,1,1,1,1,1,1,1 -ScoresCurada 1,0,0,0.5,0,1,0.5,1,1,1 -RnfOk
- Salida literal del script: Totales de medida: capas 10.0, curada 6.0, diferencia neta 4.0; Resultado: sin fallos; exit 0
- Interpretación registrada: con RNF-1 y RNF-6 cumplidos, «adoptar» si capas ≥ 8,0, diferencia neta ≥ 2,0 y sin fallos graves; adopción final condicionada a confirmar RNF-2 en T10. Búsqueda semántica: no procede (0 casos).
- Visto bueno de la mantenedora: dado el 2026-12-15; veredicto registrado «adoptar», condicionado a confirmar RNF-2 en T10.
## T9 — Secreto ficticio y arranque vacío
- Fecha local: 2026-12-16
- Secreto ficticio: entrada temporal FUERA del repo con un correo inventado; `Find-SecretIssueType` devolvió solo el tipo (correo electronico); aviso sin repetir el valor. Coincidencias del valor inventado en el repo: 0. Temporal borrado y verificado.
- Arranque vacío: carpeta temporal con solo la memoria breve (16 líneas visibles ≤30), sin índice ni áreas; basta para trabajar según RF-7. Temporal borrado y verificado.
- Nada de esto quedó en memoria, resumen ni acta (solo tipo y resultado).

## Nota de alcance privado (2026-12-16)
- Browse MCP en Chrome y la conexión con LM Studio (modelo local) son configuración privada del perfil de la persona usuaria en este PC: no forman parte de la plantilla Base (`main`), ni de la rama experimental, ni deben incluirse en un proyecto nuevo genérico.
- La carpeta `specs/005-instalar-browse-mcp/` es trabajo local de otra sesión y ningún commit de la spec 004 la incluye.
- La línea de estado de la spec 005 que entró en MEMORY.md con el commit de migración a595ba1 se EXCLUIRÁ del historial experimental antes de cualquier push o promoción a `main` (decisión de la mantenedora, 2026-12-16). La rama experimental aún no se ha subido, así que esa limpieza es posible sin reescribir nada público.
- Verificado el 2026-12-16: el `opencode.json` del repo no contiene browse, lmstudio ni localhost:1234.

## Decisión de tenencia (2026-12-16)
- La plantilla básica se queda en `main` y la mejora de memoria se queda en la rama `experimental/memoria-escalable`: NO se promocionará la experimental a `main`. Quedan separadas a propósito.
- Por tanto, la nota anterior de «excluir la línea 005 del historial antes de una promoción» queda sustituida por esta decisión: no habrá promoción ni push de la experimental como plantilla pública.
- Cuando la spec 004 esté cerrada, se avisará y se creará un repositorio NUEVO y PRIVADO en GitHub para compartir con el compañero, generado desde la experimental mediante `scripts/nuevo-proyecto.ps1`. Ojo verificable: ese script copia casi todo el árbol, así que la generación se hará desde una copia limpia de la rama SIN la carpeta local `specs/005-instalar-browse-mcp/` en el árbol (comprobar que el primer commit del repo privado no la contiene); el MEMORY.md del proyecto nuevo nace además como plantilla vacía por el propio script.
