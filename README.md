# claude-guardianes

> **English:** Three Claude Code subagents that review risky changes (money, database schema, permissions). Rules live in plain text files and a free OpenRouter model reads the code. Docs below are in Spanish.

Tres subagentes de [Claude Code](https://docs.claude.com/en/docs/claude-code) que revisan los cambios delicados de un proyecto: dinero, esquema de base de datos y permisos. Cada uno tiene sus reglas en un archivo de texto, y la lectura del código la hace un modelo gratis de [OpenRouter](https://openrouter.ai) para no gastar tokens de Claude en eso.

Los hice para un sistema de tesorería en Next.js con Supabase. Aquí dejé la parte que sirve en cualquier proyecto; las reglas son de ejemplo y hay que ajustarlas a tus tablas.

## Cómo funciona

Cuando un cambio toca dinero, esquema o permisos, Claude Code llama al guardián que toca (`.claude/agents/`). El guardián corre `scripts/guardian-review.sh` con los archivos, o sin nada para revisar el diff de git. El script manda las reglas de `.claude/guardian-rules/` y el código a OpenRouter, y regresa el veredicto: aprobado, bloqueado o requiere ajustes.

## Instalación

Copia `.claude/` y `scripts/` a la raíz de tu proyecto. Necesitas `bash`, `curl`, `jq` y `git`.

```bash
cp .env.example .env.local   # pon aquí tu OPENROUTER_API_KEY
scripts/guardian-review.sh dinero-guardian supabase/migrations/0012_pagos.sql
```

Para usar otro modelo, cambia `GUARDIAN_MODEL`. Los modelos `:free` tienen límites y cambian seguido.

## Ojo con tu código

El diff sale de tu máquina hacia OpenRouter y el proveedor del modelo, y los modelos gratis pueden guardar lo que reciben. Si el código no se puede compartir, usa un modelo de pago que no guarde datos o no uses esto.

Tampoco reemplaza pruebas ni una revisión de una persona en cambios de dinero. Es una segunda opinión.

Licencia MIT.
