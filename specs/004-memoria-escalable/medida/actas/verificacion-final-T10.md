# Acta de verificación final T10 — Memoria escalable en capas

**Fecha:** 16 de diciembre de 2026  
**Rama:** experimental/memoria-escalable  
**Objetivo:** Cierre de T10: verificación RF/RNF, conteo de líneas, coste/servicios, arranques en frío, revisión de textos y constancia de main intacta.

## 1. Conteo inicial y límites

- `MEMORY.md`: **22 líneas no vacías** ≤ 30 (límite RF-6 / RNF-6).
- `memory/index.md`: **4 líneas no vacías** ≤ 20 (límite RF-6 / RNF-6).
- No se abrieron índices de área ni detalle al contar.

## 2. Coste y servicios

- **Cero**: No se incorporaron nuevos servicios, ni dependencias de pago, ni infraestructura obligatoria.
- El único archivo nuevo fue `count_lines.bat` (propia de esta tarea, sin commitear), que no representa servicio alguno.

## 3. Arranques en frío (RNF-2)

- Mediciones realizadas por la persona mantenedora cerrando totalmente la app de OpenCode entre intento e intento:
  - 6,5 s
  - 7,24 s
  - 7 s
- Ordenadas: 6,5 / 7 / 7,24 → **mediana 7 s ≤ 3 min**. Pasa RNF-2.
- Entorno anotado: Windows 11 Pro 26H2 (build 26300.10251), 64 bits; RAM instalada 32,0 GB (31,2 GB utilizable).
- **No se incluyeron identificadores de dispositivo ni Id. de producto**, como pide la tarea.

## 4. Revisión de textos (RNF-5)

- Sin datos reales ni secretos en los textos tocados por T10.
- La única excepción conocida es la frase ficticia de T9, ya eliminada y fuera del repo.
- Textos en español sencillo, sin valores confidenciales.

## 5. Nota del reviewer de RNF-7 (cita literal)

> «El usuario explicó con sus palabras la diferencia entre resumen (nota breve de lo que conoce y desea), índice (búsqueda rápida para decidir dónde profundizar) y detalle (datos adicionales con menor peso pero relevantes). Además, abrió el índice, seleccionó el área técnica y localizó la decisión technical-001 con su motivo, cumpliendo el criterio de RNF-7.»

## 6. Resultado de `.\scripts\verificar-plantilla.ps1`

```
Resultado: sin fallos
[OK]    Sintaxis de scripts (.ps1)
[OK]    JSON estricto
[OK]    JSONC (opencode.json y .jsonc)
[OK]    Frontmatter de agentes y comandos
[OK]    Sincronia de skills
[OK]    Sin BOM
[OK]    Sin secretos reales
[OK]    Documentacion publica de scripts
[OK]    Comandos utiles identicos en AGENTS.md y CLAUDE.md
[OK]    Cabecera Primeros 10 minutos antes del indice
[OK]    Exclusiones solo-Base en la copia
```

## 7. Rama experimental / main intacta

- **Rama actual:** `experimental/memoria-escalable`
- **Hash de main:** `75a523f4ba8b82644bba29e815eb34b99721c435`
- Los cambios de T10 quedan sin commitear en el árbol de la rama experimental; `main` no se tocó.

## 8. Actualización de MEMORY.md

Se retirará de «Estado actual» la condición «condicionada a confirmar RNF-2 en T10» y se dejará constancia breve de que T10 quedó cerrada (mediana 7 s; RNF-7 apto según reviewer) manteniendo que `main` sigue en v1.2.8.