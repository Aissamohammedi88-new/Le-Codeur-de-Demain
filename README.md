<div align="center">

# 🧠 Le Codeur de Demain

**Un agent local de génération de code, multi-langages, basé sur Qwen2.5-Coder.**
Architecture en 6 crates Rust · compilation JSON stricte · sandbox · zéro dépendance cloud.

[![Rust](https://img.shields.io/badge/rust-1.75%2B-orange.svg)](https://www.rust-lang.org/)
[![Ollama](https://img.shields.io/badge/ollama-qwen2.5--coder:7b-black.svg)](https://ollama.com/)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](#-license)
[![Tests](https://img.shields.io/badge/tests-20%2F20-success.svg)](#-tests)
[![Local-First](https://img.shields.io/badge/local--first-✓-purple.svg)](#-why-local)

[Architecture](#-architecture) · [Modelfile](#-modelfile) · [Installation](#-installation) · [Usage](#-usage) · [Tests](#-tests) · [Récupération](#-récupération-ecryptfs) · [Livrables](#-livrables)

</div>

---

## 🎯 Le projet

**Le Codeur de Demain** est un agent local qui :

1. **ingère** un projet source (arborescence, fichiers, `package.json`, `Cargo.toml`, `pubspec.yaml`…)
2. **construit un IR** (Intermediate Representation) — un modèle commun à tous les langages
3. **planifie** une stratégie de génération (fichiers, ordre, dépendances)
4. **génère** du code via un LLM local (**Qwen2.5-Coder 7B** via Ollama)
5. **compile** vers la cible demandée (Python, React/TSX, Dart/Flutter, Rust…)
6. **vérifie** dans un sandbox avant de livrer

Pas de cloud, pas de clé API, pas de quota. Tout tourne sur ta machine.

---

## 🧬 Why Local?

|  | Copilot / ChatGPT | **Le Codeur de Demain** |
|---|---|---|
| **Prix** | $10–$30/mois | **$0** |
| **Données** | Envoyées au cloud | **Restent sur ton disque** |
| **Offline** | ❌ | **✅** |
| **Modèle** | Propriétaire | **Open-weight** (Qwen2.5-Coder) |
| **Extensible** | ❌ | **✅** (6 crates indépendants) |

---

## 🏗️ Architecture

Le projet est découpé en **6 crates Rust** aux responsabilités strictes :
