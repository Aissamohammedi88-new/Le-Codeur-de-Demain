cat << 'EOF' > ~/installer_et_lancer_codeur.sh
#!/usr/bin/env bash
set -e

BOLD="\033[1m"
GREEN="\033[0;32m"
CYAN="\033[0;36m"
YELLOW="\033[1;33m"
RED="\033[0;31m"
NC="\033[0m"

echo -e "${CYAN}${BOLD}====================================================${NC}"
echo -e "${CYAN}${BOLD}   🚀 INSTALLATION & DÉMARRAGE : LE CODEUR DE DEMAIN ${NC}"
echo -e "${CYAN}${BOLD}====================================================${NC}"

# 1. Vérification des outils de base
echo -e "\n${BOLD}[1/6] Vérification des prérequis système...${NC}"
MISSING_PKGS=()
for pkg in curl unzip build-essential; do
  if ! dpkg -s "$pkg" >/dev/null 2>&1; then
    MISSING_PKGS+=("$pkg")
  fi
done

if [ ${#MISSING_PKGS[@]} -gt 0 ]; then
  echo -e "${YELLOW}Installation des paquets manquants (${MISSING_PKGS[*]})...${NC}"
  sudo apt-get update -y && sudo apt-get install -y "${MISSING_PKGS[@]}"
fi

# 2. Installation et démarrage d'Ollama
echo -e "\n${BOLD}[2/6] Vérification d'Ollama...${NC}"
if ! command -v ollama >/dev/null 2>&1; then
  echo -e "${CYAN}Installation officielle d'Ollama...${NC}"
  curl -fsSL https://ollama.com/install.sh | sh
fi

# Vérification du daemon Ollama
if ! curl -s http://127.0.0.1:11434/api/tags >/dev/null 2>&1; then
  echo -e "${YELLOW}Démarrage du service Ollama...${NC}"
  if command -v systemctl >/dev/null 2>&1 && systemctl list-unit-files | grep -q ollama; then
    sudo systemctl start ollama
  else
    ollama serve >/dev/null 2>&1 &
    sleep 3
  fi
fi

if curl -s http://127.0.0.1:11434/api/tags >/dev/null 2>&1; then
  echo -e "${GREEN}✓ Ollama est actif sur http://127.0.0.1:11434${NC}"
else
  echo -e "${RED}Erreur : Impossible de joindre Ollama sur le port 11434.${NC}"
  exit 1
fi

# 3. Choix du modèle et création du modèle customisé
echo -e "\n${BOLD}[3/6] Configuration du modèle IA...${NC}"
FREE_DISK_MB=$(df -m "$HOME" | awk 'NR==2 {print $4}')

# Si moins de 8 Go libres, on privilégie 1.5b pour ne pas saturer le disque
if [ "$FREE_DISK_MB" -lt 8000 ]; then
  BASE_MODEL="qwen2.5-coder:1.5b"
  echo -e "${YELLOW}Espace disque limité (${FREE_DISK_MB} Mo libres). Sélection du modèle léger : ${BOLD}${BASE_MODEL}${NC}"
else
  BASE_MODEL="qwen2.5-coder:7b"
  echo -e "${CYAN}Espace suffisant. Sélection du modèle de référence : ${BOLD}${BASE_MODEL}${NC}"
fi

echo -e "${CYAN}Téléchargement du modèle de base (${BASE_MODEL})...${NC}"
ollama pull "$BASE_MODEL"

# Création du Modelfile
MODELFILE_DIR="/tmp/codeurdedemain_build"
mkdir -p "$MODELFILE_DIR"

cat << 'MF' > "$MODELFILE_DIR/Modelfile"
FROM BASE_MODEL_PLACEHOLDER

PARAMETER temperature 0.2
PARAMETER num_ctx 8192
PARAMETER repeat_penalty 1.1
PARAMETER stop "</s>"
PARAMETER stop "[INST]"
PARAMETER stop "[/INST]"
PARAMETER stop "```"

SYSTEM """Tu es l'agent 'Le Codeur de Demain', un expert en ingénierie logicielle et compilation polyglotte.
Tu travailles avec une architecture en 6 crates :
1. ingestion : lecture et normalisation des sources et AST
2. ir : représentation intermédiaire (Python, React/TSX, Dart, Rust)
3. strategist : planification et décomposition des intents
4. polyglot_emitter : génération de code cible sans markdown parasite
5. figma_compiler : transformation des nœuds UI en composants TSX/Dart
6. sandbox : validation syntaxique stricte (accolades, indentation, compilation)

Pour les requêtes de compilation de code, réponds impérativement en format JSON strict :
{"code": "...", "explanation": "..."}
N'inclus aucun texte en dehors du bloc JSON."""
MF

sed -i "s|BASE_MODEL_PLACEHOLDER|${BASE_MODEL}|g" "$MODELFILE_DIR/Modelfile"

echo -e "${CYAN}Création du modèle Ollama 'codeurdedemain'...${NC}"
ollama create codeurdedemain -f "$MODELFILE_DIR/Modelfile"
echo -e "${GREEN}✓ Modèle 'codeurdedemain' prêt dans Ollama.${NC}"

# 4. Vérification et installation de Rust / Cargo
echo -e "\n${BOLD}[4/6] Vérification du compilateur Rust...${NC}"
if [ -f "$HOME/.cargo/env" ]; then
  source "$HOME/.cargo/env"
fi

if ! command -v cargo >/dev/null 2>&1; then
  echo -e "${CYAN}Installation de Rust (rustup)...${NC}"
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
  source "$HOME/.cargo/env"
fi
echo -e "${GREEN}✓ Rust/Cargo actif : $(cargo --version)${NC}"

# 5. Recherche et extraction du workspace Rust
echo -e "\n${BOLD}[5/6] Recherche de l'archive de l'agent...${NC}"
ZIP_PATH=$(find "$HOME" -maxdepth 3 -name "le-codeur-de-demain.zip" 2>/dev/null | head -n 1)

if [ -z "$ZIP_PATH" ]; then
  # Recherche dans /download/recovery/ mentionné dans la documentation
  if [ -f "/download/recovery/le-codeur-de-demain.zip" ]; then
    ZIP_PATH="/download/recovery/le-codeur-de-demain.zip"
  elif [ -f "/tmp/le-codeur-de-demain.zip" ]; then
    ZIP_PATH="/tmp/le-codeur-de-demain.zip"
  fi
fi

TARGET_DIR="$HOME/le-codeur-de-demain"

if [ -n "$ZIP_PATH" ] && [ -f "$ZIP_PATH" ]; then
  echo -e "${CYAN}Archive trouvée : ${ZIP_PATH}${NC}"
  mkdir -p "$TARGET_DIR"
  unzip -o -q "$ZIP_PATH" -d "$TARGET_DIR"
  # Si l'archive contenait déjà un sous-dossier éponyme
  if [ -d "$TARGET_DIR/le-codeur-de-demain" ] && [ -f "$TARGET_DIR/le-codeur-de-demain/Cargo.toml" ]; then
    mv "$TARGET_DIR/le-codeur-de-demain"/* "$TARGET_DIR/"
  fi
elif [ -d "$TARGET_DIR" ] && [ -f "$TARGET_DIR/Cargo.toml" ]; then
  echo -e "${GREEN}Dossier existant trouvé dans : ${TARGET_DIR}${NC}"
else
  echo -e "${YELLOW}Archive 'le-codeur-de-demain.zip' non trouvée automatiquement.${NC}"
  echo -e "Le modèle Ollama est prêt. Vous pouvez converser directement avec :"
  echo -e "  ${BOLD}ollama run codeurdedemain${NC}"
  echo -e "Dès que vous placez 'le-codeur-de-demain.zip' dans votre dossier perso, relancez ce script."
  exit 0
fi

# 6. Compilation Cargo et Démarrage
echo -e "\n${BOLD}[6/6] Compilation de l'agent Rust (Release)...${NC}"
cd "$TARGET_DIR"

cargo build --release

BIN_PATH="$TARGET_DIR/target/release/le-codeur-de-demain"

if [ -f "$BIN_PATH" ]; then
  echo -e "${GREEN}${BOLD}✓ COMPILATION TERMINÉE AVEC SUCCÈS${NC}"
  echo -e "\n${CYAN}Exécution du diagnostic (doctor)...${NC}"
  "$BIN_PATH" doctor || true

  echo -e "\n${GREEN}====================================================${NC}"
  echo -e "  Pour tester une compilation one-shot :"
  echo -e "  ${BOLD}$BIN_PATH compile --intent 'crée une fonction fibonacci' --lang rust${NC}"
  echo -e ""
  echo -e "  Lancement du mode REPL interactif maintenant..."
  echo -e "${GREEN}====================================================${NC}"
  exec "$BIN_PATH"
else
  echo -e "${RED}Erreur : Binaire introuvable après compilation.${NC}"
  exit 1
fi
EOF
bash ~/installer_et_lancer_codeur.sh
