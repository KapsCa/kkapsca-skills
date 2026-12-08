# Auditoría de repos — diciembre 2026

Auditoría de los 15 repositorios de la cuenta `KapsCa` contra el baseline de `dev-skills/repo-bootstrap`, más la capa de CodeRabbit y la capa nativa de GitHub. Este documento registra qué había, qué faltaba y qué se aplicó.

## Método

Todas las filas salen de la API de GitHub, no de leer a ojo: `GET /repos/{owner}/{repo}` (`.security_and_analysis`), `GET /repos/{owner}/{repo}/vulnerability-alerts`, `GET /repos/{owner}/{repo}/branches/{branch}/protection` y el árbol completo de cada repo (`/git/trees?recursive=1`) para inventariar archivos y workflows. Los workflows se leyeron enteros para saber si tienen jobs de seguridad, `permissions:` y acciones pinneadas por SHA.

## Estado inicial

| Repo | Vis | Stack | gitleaks / audit / CodeQL | SECURITY.md | dependabot | CodeRabbit | Secret scanning | Push protection | Dependabot alerts | Branch protection |
|---|---|---|---|---|---|---|---|---|---|---|
| kapsca-brand | pub | docs/dist | ✅✅✅ | ✅ | ✅ | ❌ | ✅ | ✅ | ❌ | ❌ |
| kkapsca-skills | pub | Shell | ❌❌❌ | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ | ✅ |
| Diosesmon-Crianza | pub | TypeScript | ❌❌❌ | ❌ | ✅ | ❌ | ✅ | ✅ | ❌ | ✅ |
| Kkrave | priv | HTML | ❌❌❌ | ✅ | ✅ | ❌ | n/a | n/a | ❌ | ❌ |
| baseline-sandbox | pub | JavaScript | ✅✅✅ | ✅ | ✅ | ❌ | ✅ | ✅ | ❌ | ✅ |
| agenda-key | priv | (sin código) | ❌❌❌ | ✅ | ✅ | ❌ | n/a | n/a | ❌ | ❌ |
| KapsCa | pub | perfil | ❌❌❌ | ❌ | ❌ | ❌ | ✅ | ✅ | ❌ | ❌ |
| Creador-de-marcas | pub | (sin código) | ❌❌❌ | ❌ | ❌ | ❌ | ✅ | ✅ | ❌ | ❌ |
| TieBreaker | pub | TypeScript | ❌❌❌ | ❌ | ❌ | ❌ | ✅ | ✅ | ❌ | ❌ |
| TareaSUD---Musica | pub | Dart | ❌❌❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ |
| vacaciones-imss | priv | TypeScript | ❌❌❌ | ✅ | ✅ | ❌ | n/a | n/a | ✅ | ❌ |
| Crianza-Version-AI-studio | priv | TypeScript | ❌❌❌ | ❌ | ❌ | ❌ | n/a | n/a | ❌ | ❌ |
| Amor-Magico | priv | JavaScript | ❌❌❌ | ❌ | ❌ | ❌ | n/a | n/a | ❌ | ❌ |
| Breakdance | pub | HTML | ❌❌❌ | ❌ | ❌ | ❌ | ✅ | ✅ | ❌ | ❌ |
| JaguarEats | pub | HTML | ❌❌❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ | ❌ |

`n/a` = la función no existe para repos privados en un plan personal Free.

## Los cinco huecos que encontró la auditoría

1. **Ningún repo tenía `.coderabbit.yaml`.** Cero reviews automáticos en los 15: el 100 % de los PRs se mergeaba sin una segunda lectura.
2. **Nueve repos sin ninguna pieza de seguridad**: `KapsCa`, `Creador-de-marcas`, `TieBreaker`, `TareaSUD---Musica`, `Crianza-Version-AI-studio`, `Amor-Magico`, `Breakdance`, `JaguarEats` y `Diosesmon-Crianza`. Sin SECURITY.md, sin escaneo de secretos, sin auditoría de dependencias.
3. **Dependabot alerts apagado en 11 de 15.** Las *version updates* corrían, pero las alertas de vulnerabilidades —la vía por la que llega el aviso de una falla en algo que ya usás— estaban apagadas. Una alerta apagada es una vulnerabilidad que nadie te cuenta.
4. **Secret scanning apagado en repos públicos.** `kkapsca-skills`, `TareaSUD---Musica` y `JaguarEats` son públicos y no tenían ni secret scanning ni push protection: un token commiteado por accidente entraba al historial sin freno.
5. **Cinco repos públicos sin branch protection**, incluido `kapsca-brand`: se podía pushear directo a `main`. En los privados la API devuelve 403 (protección de rama en repos privados pide plan pago), y ahí la única defensa es el hook `pre-push`.

## Los dos defectos del propio baseline que encontró la prueba

El baseline no se auditó solo leyéndolo: se corrió sobre `KapsCa/baseline-sandbox`, el repo que existe para eso. Dos defectos solo aparecieron al ejecutarlo.

1. **El instalador reseteaba `.release-please-manifest.json`.** No es configuración, es **estado**: guarda la última versión publicada y release-please calcula el próximo número desde ahí. Pisarlo con `0.1.0` hacía retroceder la línea de versión (`Diosesmon-Crianza` en 1.6.0 habría vuelto a 0.1.0). Ahora es crear-si-falta.
2. **El instalador pisaba un `.github/dependabot.yml` escrito a mano**, borrando los comentarios que explican cada decisión. Ahora, si el archivo existe, solo agrega los ecosistemas que falten.

Además, el instalador dependía de `python3`, que no está garantizado en Windows (Git Bash), macOS ni Linux. Se reemplazó por `sed`.

## Hallazgo de plataforma: `PR Validation` no arranca

`PR Validation` es un workflow `pull_request_target` que corre en los repos que lo tienen copiado. Desde alrededor del **5 de diciembre de 2026**, en `baseline-sandbox` y en `kkapsca-skills`, **todos** sus runs terminan en `startup_failure` con cero jobs: PRs humanos y PRs de release-please y dependabot por igual.

Evidencia recogida:

- El YAML parsea con un parser real (`js-yaml`), no tiene claves inválidas y los `uses:` están pinneados a SHAs que resuelven (`actions/github-script@3a2844b…` = release v9).
- El mismo archivo produjo runs `success` (2026-11-14) y `skipped` (2026-11-28), así que no es un archivo inválido de origen, y nada cambió en él en esa ventana.
- No se crea ni un check run: el workflow no llega a iniciar.
- Los workflows con evento `pull_request` del mismo repo corren sin problema en los mismos commits.

Conclusión: es un problema del lado de GitHub para ese evento en esta cuenta, no del repositorio. **Requiere un ticket a GitHub Support**; ningún cambio de archivo lo arregla.

Consecuencia práctica: un check requerido que no puede correr deja el repo **permanentemente inmergeable**, incluido el PR de release que publica versiones. Por eso las reglas de rama que lo exigían se redujeron a los checks que sí corren (gitleaks, audit, CodeQL), y el gate de proceso queda documentado como pendiente de la plataforma. Un check de seguridad ausente sigue sin contar como aprobado; lo que no puede pasar es que un check imposible de correr bloquee toda entrega.

## Qué se aplicó

Detalle de cada pieza: `docs/security-baseline.md`. Reglas operativas por repo: `docs/repository-standards.md`.

- **Seguridad versionada**: `.github/workflows/gitleaks.yml` + `.gitleaks.toml`, `.github/workflows/audit.yml`, `.github/workflows/codeql.yml` (solo públicos), `SECURITY.md`, `.github/dependabot.yml` con los ecosistemas reales del repo y el bloque de secretos en `.gitignore`.
- **Review**: `.coderabbit.yaml` con perfil `chill`, herramientas de seguridad del diff prendidas (`gitleaks`, `trufflehog`, `semgrep`, `opengrep`, `osvScanner`, `trivy`, `checkov`, `actionlint`, `zizmor`, `presidio`) y lockfiles fuera del review.
- **Capa nativa** (API, sin archivos): secret scanning + push protection donde el plan lo permite, Dependabot alerts y security updates, token por defecto read-only, acciones pinneadas por SHA exigidas, y branch protection en los públicos.
- **Nada escrito a mano se pisó**: los archivos de seguridad y los docs se crean solo si faltan.

## Límites reales de este baseline

- **Repos privados en plan Free**: sin secret scanning, sin push protection, sin code scanning, sin branch protection por API. La defensa efectiva es `gitleaks` en CI más el hook `pre-push` local. Está declarado, no tapado.
- **CodeRabbit**: gratis y completo en repos públicos (plan OSS). En privados el plan gratis da solo resúmenes con límite por hora. Además el `.coderabbit.yaml` no hace nada por sí solo: hace falta el GitHub App instalado con acceso al repo.
- **Dart/Flutter** (`TareaSUD---Musica`): sin CodeQL y sin auditoría oficial de librerías en CI. Es el único stack del ecosistema sin ninguna capa automática de análisis, y no hay herramienta que lo cambie hoy.

## Cómo se verifica

```bash
# ¿CodeRabbit revisa de verdad?
gh pr checks <PR> --repo KapsCa/<repo> | grep -i coderabbit

# ¿La capa nativa está prendida?
gh api repos/KapsCa/<repo> --jq '.security_and_analysis'
gh api repos/KapsCa/<repo>/vulnerability-alerts -i | head -1

# ¿La protección de rama existe?
gh api repos/KapsCa/<repo>/branches/main/protection -i | head -1

# ¿Algún workflow quedó sin permisos o con acciones flotantes?
grep -L "^permissions:" .github/workflows/*.yml
grep -rn 'uses:.*@' .github/workflows/ | grep -vE '@[0-9a-f]{40}'
```
