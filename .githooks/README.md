# Gatekeeper de menciones

Estos hooks impiden que nombres de asistentes de IA / proveedor / modelo
(patrón `claude|anthropic`, sin distinguir mayúsculas) entren al repositorio,
tanto en el **contenido** de los archivos (`pre-commit`) como en el **mensaje**
de commit (`commit-msg`, p. ej. trailers `Co-Authored-By`).

## Activación (una vez por clon)

Los hooks nativos de git no viajan solos; hay que apuntarlos:

```bash
git config core.hooksPath .githooks
```

En este clon ya quedó configurado.

## Ampliar el patrón

Edita la variable `pattern` en `pre-commit` y `commit-msg`. El propio directorio
`.githooks/` se excluye del escaneo, por eso aquí sí se pueden nombrar los
términos sin que el hook se bloquee a sí mismo.

## Saltarlo (no recomendado)

`git commit --no-verify` omite los hooks. Evítalo salvo emergencia.
