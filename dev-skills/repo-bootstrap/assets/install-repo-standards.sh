#!/usr/bin/env bash

set -euo pipefail

SKILL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(git rev-parse --show-toplevel 2>/dev/null || true)"

if [[ -z "$REPO_ROOT" ]]; then
  printf 'Error: ejecuta este script dentro de un repositorio git.\n' >&2
  exit 1
fi

REPO_NAME="$(basename "$REPO_ROOT")"
TEMPLATES="${SKILL_DIR}/templates"
GITIGNORE_MARKER="# >>> repo-bootstrap: secretos y credenciales >>>"

# Conjunto canonico de etiquetas, el mismo banco que usa KapsCa/kkapsca-skills.
# Las convenciones type:* / status:* arrancan en el primer commit: los cuatro
# type:* son los que la validacion de PR reconoce (labels que empiezan con
# 'type:'), y los dos status:* son los que usan el flujo de issues y el chequeo
# de issue aprobada. Los colores y descripciones son exactamente los de alla.
LABEL_NAMES=(type:feature type:chore type:docs type:bug status:approved status:needs-review)
LABEL_COLORS=(A2EEEF D4C5F9 0E8A16 D73A4A 0E8A16 FBCA04)
LABEL_DESCRIPTIONS=(
  'Pull request adds a feature'
  'Pull request updates tooling or repository maintenance'
  'Documentation-only changes'
  'Pull request fixes a defect'
  'Issue approved for implementation'
  'Issue needs maintainer review'
)

# El hook pre-push se pisa solo si se pide explicitamente, como dice el SKILL.md.
REINSTALL_HOOK=false
if [[ "${1:-}" == "--reinstall-hook" ]]; then
  REINSTALL_HOOK=true
fi

mkdir -p "$REPO_ROOT/.git/hooks"
mkdir -p "$REPO_ROOT/.github/workflows"
mkdir -p "$REPO_ROOT/docs"

# ---------------------------------------------------------------------------
# install_if_missing: copia solo si el destino no existe todavia.
#
# install(1) no tiene --no-clobber, asi que el chequeo es explicito. Se usa para
# los archivos de seguridad, porque un .gitleaks.toml o un SECURITY.md que ya
# existen pueden estar ajustados a mano y pisarlos seria peor que no hacer nada.
# ---------------------------------------------------------------------------
install_if_missing() {
  local source="$1"
  local target="$2"
  local mode="${3:-0644}"

  if [[ -e "$target" ]]; then
    printf '↷ conservado, ya existia: %s\n' "${target#"$REPO_ROOT"/}"
    return 0
  fi

  install -m "$mode" "$source" "$target"
  printf '✓ instalado: %s\n' "${target#"$REPO_ROOT"/}"
}

# ---------------------------------------------------------------------------
# repo_is_public: imprime true, false o unknown.
#
# CodeQL solo funciona gratis en repos publicos: en privados necesita una
# licencia de GitHub Code Security. Si no se puede determinar, se asume que no
# corresponde instalarlo, porque un workflow que falla siempre es peor que no
# tener el workflow.
#
# Se llama siempre dentro de $( ), asi que el cd no afecta al llamador.
# ---------------------------------------------------------------------------
repo_is_public() {
  if ! command -v gh >/dev/null 2>&1; then
    printf 'unknown'
    return 0
  fi

  local is_private=''
  if cd "$REPO_ROOT" 2>/dev/null; then
    is_private="$(gh repo view --json isPrivate --jq '.isPrivate' 2>/dev/null)" || is_private=''
  fi

  case "$is_private" in
    true)  printf 'false' ;;
    false) printf 'true' ;;
    *)     printf 'unknown' ;;
  esac
}

# ---------------------------------------------------------------------------
# install_dependabot: arma .github/dependabot.yml con un bloque por ecosistema.
#
# Un ecosistema declarado sin archivos de dependencias hace FALLAR su trabajo de
# Dependabot. Por eso se declara github-actions siempre, y el resto solo si el
# repo tiene los archivos correspondientes.
#
# Si el archivo YA existe no se pisa: se le agregan solo los ecosistemas que
# falten. Un dependabot.yml escrito a mano tiene comentarios con el porque de
# cada decision, y regenerarlo los borra sin avisar. La excepcion son los
# ecosistemas: si el repo sumo un stack, ese bloque tiene que aparecer.
# ---------------------------------------------------------------------------
install_dependabot() {
  local target="$REPO_ROOT/.github/dependabot.yml"
  local ecosystems=()
  local ecosystem
  local missing=()

  if [[ -f "$REPO_ROOT/package-lock.json" ]]; then
    ecosystems+=(npm)
  fi
  if [[ -f "$REPO_ROOT/go.mod" ]]; then
    ecosystems+=(gomod)
  fi
  if [[ -f "$REPO_ROOT/requirements.txt" || -f "$REPO_ROOT/poetry.lock" || -f "$REPO_ROOT/Pipfile.lock" ]]; then
    ecosystems+=(pip)
  fi
  if [[ -f "$REPO_ROOT/pubspec.yaml" ]]; then
    ecosystems+=(pub)
  fi

  if [[ -f "$target" ]]; then
    for ecosystem in "${ecosystems[@]}"; do
      if ! grep -q "package-ecosystem: *${ecosystem}$" "$target"; then
        missing+=("${ecosystem}")
      fi
    done

    if [[ ${#missing[@]} -eq 0 ]]; then
      printf '\342\206\267 conservado, ya existia: .github/dependabot.yml\n'
      return 0
    fi

    for ecosystem in "${missing[@]}"; do
      printf '\n' >> "$target"
      cat "$TEMPLATES/dependabot-ecosystems/${ecosystem}.yml" >> "$target"
    done
    printf '\342\234\223 ampliado: .github/dependabot.yml (agregado: %s)\n' "$(IFS=', '; printf '%s' "${missing[*]}")"
    return 0
  fi

  install -m 0644 "$TEMPLATES/dependabot.yml" "$target"

  if [[ ${#ecosystems[@]} -gt 0 ]]; then
    for ecosystem in "${ecosystems[@]}"; do
      cat "$TEMPLATES/dependabot-ecosystems/${ecosystem}.yml" >> "$target"
    done
    printf '✓ instalado: .github/dependabot.yml (github-actions, %s)\n' "$(IFS=', '; printf '%s' "${ecosystems[*]}")"
  else
    printf '✓ instalado: .github/dependabot.yml (solo github-actions: no detecte otros ecosistemas)\n'
  fi
}

# ---------------------------------------------------------------------------
# merge_gitignore: agrega el fragmento de secretos una sola vez.
#
# No reemplaza el .gitignore existente: le suma un bloque marcado. Si el marcador
# ya esta, no hace nada. Es idempotente y no toca lo que el proyecto ya tenia.
# ---------------------------------------------------------------------------
merge_gitignore() {
  local target="$REPO_ROOT/.gitignore"

  if [[ -f "$target" ]] && grep -qF "$GITIGNORE_MARKER" "$target"; then
    printf '↷ conservado, ya existia: .gitignore (bloque de secretos presente)\n'
    return 0
  fi

  # El separador se decide ANTES de abrir el archivo para escritura, para no
  # leer y escribir el mismo archivo en la misma operacion.
  local separator=''
  if [[ -s "$target" ]]; then
    separator=$'\n'
  fi

  {
    printf '%s' "$separator"
    printf '%s\n' "$GITIGNORE_MARKER"
    cat "$TEMPLATES/gitignore-security.txt"
  } >> "$target"

  printf '✓ fusionado: .gitignore (bloque de secretos agregado)\n'
}

# ---------------------------------------------------------------------------
# install_labels: crea o actualiza el conjunto canonico de etiquetas con gh.
#
# La convencion type:* / status:* debe funcionar desde el primer commit: los
# cuatro type:* son los que la validacion de PR reconoce (todo label que
# empieza con 'type:'), y los dos status:* son los que usan el flujo de issues
# y el chequeo de issue aprobada. Los colores y descripciones son los mismos
# que usa kkapsca-skills, para que todo el ecosistema quede visualmente igual.
#
# Solo-agrega: no toca los defaults de GitHub ni los labels que el proyecto
# agrego por su cuenta. gh label create --force crea o actualiza en sitio, asi
# que la corrida es idempotente: la segunda vez deja todo exactamente igual.
#
# Es fail-soft a proposito: si gh no esta, no esta autenticado, o el CLI
# devuelve un error inesperado, imprime un aviso con el arreglo y deja que el
# bootstrap siga, en vez de abortar algo que ya dejo workflows y archivos bien
# puestos. La corrida de gh va encapsulada en un subshell para que ni un error
# individual de gh corte el resto: el cd y el exit valen solo dentro del
# subshell, como en repo_is_public.
# ---------------------------------------------------------------------------
install_labels() {
  if ! command -v gh >/dev/null 2>&1; then
    printf '%s\n' "↷ omitido: etiquetas canonicas (gh no esta instalado; por favor, instálalo desde https://cli.github.com/ y autentícate con gh auth login)"
    return 0
  fi
  if ! gh auth status >/dev/null 2>&1; then
    printf '%s\n' "↷ omitido: etiquetas canonicas (gh no esta autenticado; por favor, corre gh auth login y volve a correr este script)"
    return 0
  fi

  # La corrida de gh va encapsulada en un subshell para que ni un error
  # individual de gh corte el resto del bootstrap: el cd y el exit valen solo
  # ahi, y las leyendes ya se muestran en vivo mientras corre.
  local gh_labels_rc=0
  local row i name color description
  (
    cd "$REPO_ROOT" || exit 1
    i=0
    for name in "${LABEL_NAMES[@]}"; do
      color="${LABEL_COLORS[$i]}"
      description="${LABEL_DESCRIPTIONS[$i]}"
      if row=$(gh label create "$name" --color "$color" --description "$description" --force 2>&1); then
        printf '  ✓ %s\n' "$name"
      else
        printf '  ↷ no se pudo crear/actualizar: %s (%s)\n' "$name" "$row"
        exit 1
      fi
      i=$((i + 1))
    done
  ) || gh_labels_rc=$?

  # Si el subshell acabo bien, las seis etiquetas quedaron creadas o
  # actualizadas; si alguno fallo, se avisa y el bootstrap sigue.
  if [[ "$gh_labels_rc" -ne 0 ]]; then
    printf '%s\n' "↷ omitido: etiquetas canonicas (gh devolvio un error; el bootstrap sigue sin etiquetas)"
    return 0
  fi

  printf '✓ etiquetas: conjunto canonico listo (%s labels)\n' "${#LABEL_NAMES[@]}"
  return 0
}

# ---------------------------------------------------------------------------
# install_brand_assets: copia el set liviano de marca KapsCa a
# assets/brand/ del repo destino (vendored; SOT: KapsCa/kapsca-brand).
# Idempotente: no pisa archivos existentes y solo agrega el header del README
# si el bloque no esta (marcador 'kapsca-brand'). Fragmento:
# assets/kapsca-brand/readme-header.html.part
# ---------------------------------------------------------------------------
BRAND_DIR="${SKILL_DIR}/kapsca-brand"
install_brand_assets() {
  if [[ ! -d "$BRAND_DIR" ]]; then
    printf '\342\206\267 omitido: brand bundle no encontrado (%s)\n' "$BRAND_DIR"
    return 0
  fi
  mkdir -p "$REPO_ROOT/assets/brand"
  for f in banner.png kapsca-512.png kapsca-mono-white.svg kapsca-favicon.ico; do
    install_if_missing "$BRAND_DIR/$f" "$REPO_ROOT/assets/brand/$f"
  done
  local readme="$REPO_ROOT/README.md"
  if [[ -f "$readme" ]] && ! grep -q 'kapsca-brand' "$readme"; then
    local tmpfile
    tmpfile="$(mktemp)"
    { cat "$BRAND_DIR/readme-header.html.part"; printf '\n'; cat "$readme"; } > "$tmpfile"
    mv "$tmpfile" "$readme"
    printf '\342\234\223 header de marca agregado: README.md (bloque kapsca-brand)\n'
  elif [[ ! -f "$readme" ]]; then
    { cat "$BRAND_DIR/readme-header.html.part"; printf '\n# %s\n' "$REPO_NAME"; } > "$readme"
    printf '\342\234\223 README creado con header de marca (bloque kapsca-brand)\n'
  else
    printf '\342\206\267 conservado: README.md ya lleva el bloque kapsca-brand\n'
  fi
}
# ---------------------------------------------------------------------------
# 1. Gobernanza.
#
# Los archivos de CONTENIDO del proyecto (plantilla de PR, changelog, estandares)
# se crean solo si faltan. Pisarlos borra trabajo del proyecto: un CHANGELOG.md
# tiene el historial real, y la plantilla de PR puede estar adaptada.
#
# Esto es lo que manda el SKILL.md normativo ("created if missing; if present,
# left untouched") y lo que el script no cumplia: sobrescribia los tres.
#
# Los archivos de CONFIGURACION de release-please si se sobrescriben: son
# canonicos, los genera la herramienta y no deberian editarse a mano.
# ---------------------------------------------------------------------------
if [[ "$REINSTALL_HOOK" == true ]]; then
  install -m 0755 "$TEMPLATES/pre-push" "$REPO_ROOT/.git/hooks/pre-push"
  printf '✓ reinstalado: .git/hooks/pre-push (--reinstall-hook)\n'
else
  install_if_missing "$TEMPLATES/pre-push" "$REPO_ROOT/.git/hooks/pre-push" 0755
fi

# release-please.yml tambien es crear-si-falta: la plantilla fija una version
# concreta de la accion, y una plantilla que se queda atras degradaria en
# silencio un repo que ya actualizo la suya (paso: la plantilla tenia v4.4.1 y
# kkapsca-skills ya usaba v5.0.0). Actualizar la accion es una decision del repo,
# no un efecto de reinstalar el baseline.
install_if_missing "$TEMPLATES/release-please.yml" "$REPO_ROOT/.github/workflows/release-please.yml"
install -m 0644 "$TEMPLATES/release-please-config.json" "$REPO_ROOT/release-please-config.json"
# El manifest NO se pisa nunca: no es configuracion, es ESTADO. Guarda la ultima
# version publicada de cada paquete y release-please calcula el proximo numero a
# partir de el. Pisarlo con el valor de la plantilla (0.1.0) hace retroceder la
# linea de version: un repo en 1.6.0 volveria a 0.1.0. Por eso: crear si falta.
install_if_missing "$TEMPLATES/.release-please-manifest.json" "$REPO_ROOT/.release-please-manifest.json"

# El workflow de release-please usa a proposito el secret
# RELEASE_PLEASE_TOKEN (un PAT dedicado) en vez de GITHUB_TOKEN: los eventos
# creados con GITHUB_TOKEN no disparan otros workflows, asi que el release
# PR nunca correria los checks del repo y el auto-merge del workflow
# esperaria para siempre. Sin el secret cargado, el workflow falla en la
# primera corrida.
printf '\n⚠️  El workflow de release-please necesita el secret\n'
printf '   RELEASE_PLEASE_TOKEN (un PAT dedicado) cargado en el repo\n'
printf '   antes del primer release: sin el, el workflow falla.\n'
printf '   Detalle: .github/workflows/release-please.yml\n'

install_if_missing "$TEMPLATES/PULL_REQUEST_TEMPLATE.md" "$REPO_ROOT/.github/PULL_REQUEST_TEMPLATE.md"

# La validacion de PRs (issue aprobada, labels, commits, rutas de host) es
# contenido del proyecto: crear-si-falta, nunca pisa una adaptada a mano.
install_if_missing "$TEMPLATES/pr-validation.yml" "$REPO_ROOT/.github/workflows/pr-validation.yml"

# The PR validation workflow loads its host-path scanner from scripts/ (that is
# what makes the scanner unit-testable), so the module is a runtime dependency
# of the workflow. Created-if-missing, same as the workflow itself: never
# overwrite one already adapted by hand.
mkdir -p "$REPO_ROOT/scripts"
install_if_missing "$TEMPLATES/host-path-scan.cjs" "$REPO_ROOT/scripts/host-path-scan.cjs"

install_if_missing "$TEMPLATES/CHANGELOG.md" "$REPO_ROOT/CHANGELOG.md"
install_if_missing "$TEMPLATES/repository-standards.md" "$REPO_ROOT/docs/repository-standards.md"

# El nombre del paquete se sustituye con sed, no con python3: este instalador
# corre en Windows (Git Bash), macOS y Linux, y python3 no esta garantizado en
# ninguno. El .bak se borra en la misma linea para que la corrida siga siendo
# idempotente y no deje basura en el repo.
sed -i.bak "s/repo-name/$REPO_NAME/g" "$REPO_ROOT/release-please-config.json"
rm -f "$REPO_ROOT/release-please-config.json.bak"

# ---------------------------------------------------------------------------
# 2. Seguridad. Crear-si-falta: nunca pisa algo ya configurado.
# ---------------------------------------------------------------------------
install_if_missing "$TEMPLATES/gitleaks.yml" "$REPO_ROOT/.github/workflows/gitleaks.yml"
install_if_missing "$TEMPLATES/gitleaks.toml" "$REPO_ROOT/.gitleaks.toml"
install_if_missing "$TEMPLATES/audit.yml" "$REPO_ROOT/.github/workflows/audit.yml"
install_if_missing "$TEMPLATES/SECURITY.md" "$REPO_ROOT/SECURITY.md"

# CodeRabbit: el revisor automatico de pull requests. Es configuracion de review,
# no un chequeo ejecutable, y por eso se instala siempre (publico y privado).
# Pero el archivo SOLO no hace nada: hace falta el GitHub App instalado con
# acceso a este repo. Se avisa para que nadie confunda "tiene el archivo" con
# "esta revisando".
install_if_missing "$TEMPLATES/coderabbit.yaml" "$REPO_ROOT/.coderabbit.yaml"
printf '\n\342\232\240\357\270\217  .coderabbit.yaml instalado, pero CodeRabbit necesita el GitHub App\n'
printf '   instalado con acceso a este repo (CodeRabbit dashboard, Settings,\n'
printf '   Repositories). Verificacion: gh pr checks <PR> | grep -i coderabbit\n'

case "$(repo_is_public)" in
  true)
    install_if_missing "$TEMPLATES/codeql.yml" "$REPO_ROOT/.github/workflows/codeql.yml"
    ;;
  false)
    printf '↷ omitido: .github/workflows/codeql.yml (el repo es privado y CodeQL necesita licencia de GitHub Code Security)\n'
    printf '  Si el repo pasa a ser publico, volve a correr este script.\n'
    ;;
  *)
    printf '↷ omitido: .github/workflows/codeql.yml (no pude determinar si el repo es publico)\n'
    printf '  Causas posibles: no hay remote, o gh no esta instalado o autenticado.\n'
    printf '  Cuando el repo sea publico, volve a correr este script.\n'
    ;;
esac

install_dependabot
merge_gitignore
install_brand_assets


# ---------------------------------------------------------------------------
# 3. Etiquetas canonicas del modulo. Solo-agrega: no toca los defaults de
# GitHub ni los labels propios del proyecto. Fail-soft: si gh no esta o falla,
# se salta con un aviso en vez de abortar el bootstrap.
# ---------------------------------------------------------------------------
install_labels

printf '\n✅ Repo bootstrap aplicado en %s\n' "$REPO_ROOT"
printf 'Revisa docs/repository-standards.md para confirmar el flujo operativo.\n'
printf 'Para reinstalar el hook pre-push a proposito: %s --reinstall-hook\n' "$0"
printf 'Si el repo es publico, puedes correr tambien:\n'
printf 'bash "%s/configure-public-branch-protection.sh"\n' "$SKILL_DIR"
