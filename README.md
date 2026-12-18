# safety-and-machine-operation-guide-assistant
This project implements generative AI techniques as a knowledge-sharing tool through a mobile device-based assistant system designed for marine engineering seafarers. For demonstration, the project scope is limited to a selected machine in the ship engine room, such as an Oil Purifier.

# SMOGA — Safety and Machine Operation Guide Assistant

**Safety and Machine Operation Guide Assistant using Generative AI Program in Mobile Device for Marine Engineering Seafarers (SMOGA)**

Developed by **Group 37 — Whaleboost PVT(Ltd.)** (The Open University of Sri Lanka).

SMOGA is an offline-capable, multimodal Generative AI assistant designed to support shipboard marine engineers with real-time operational guidance, troubleshooting, safety alerts, and machine-part identification—demonstrated on shipboard **Oil Purifier** systems over a vessel's Local Area Network (LAN).

---

## 📁 Repository Structure

Aligned with the **SMOGA Configuration Management Plan (Section 3.3.1)** and multi-platform architecture:

```text
safety-and-machine-operation-guide-assistant/
├── .github/
│   ├── CODEOWNERS                    # Role-based PR review rules (CM Plan Table 4)
│   └── workflows/                    # Path-filtered CI pipelines (Flutter, React, Pytest)
│
├── apps/                             # Presentation Layer (User Interfaces)
│   ├── mobile/                       # Flutter app (Marine Engineer & Chief Engineer UI)
│   ├── web/                          # React portal (Super Admin shore-based management)
│   └── desktop/                      # Python native UI (Ship Central Computer local panel)
│
├── services/                         # Business & Intelligence Layers
│   ├── backend/                      # Python (FastAPI) / Node.js API, Auth, Sync & MongoDB
│   └── ai-engine/                    # Python AI/RAG (Qwen2.5-VL-3B, LangChain, Chroma, YOLOv8)
│
├── shared/                           # Cross-Platform Contracts & Schemas
│   ├── api-spec/                     # OpenAPI / Swagger REST contracts
│   ├── db-schemas/                   # MongoDB & Chroma collection schemas (SMOGA_Data_Model)
│   └── assets/                       # Shared SMOGA logos, icons, and branding assets
│
├── tests/                            # Quality Assurance & AI Evaluation
│   ├── integration/                  # Postman collections & API integration tests
│   └── ai-eval/                      # RAGAS & DeepEval scripts + Oil Purifier test datasets
│
├── docs/                             # Architecture diagrams, DSRS & CM Plan references
├── .gitignore                        # Ignore rules (Dart, Python, Node, AI weights, ChromaDB)
└── README.md                         # Root project overview and setup guide
```

---

## 🛠️ Tech Stack & Prerequisites

| Component | Technologies | Prerequisites |
| :--- | :--- | :--- |
| **Mobile App (`apps/mobile`)** | Flutter, Dart | Flutter SDK 3.x+, Android Studio / Xcode |
| **Web Portal (`apps/web`)** | React, Vite / Node.js | Node.js 20 LTS+, `npm` or `pnpm` |
| **Desktop App (`apps/desktop`)** | Python | Python 3.11+ |
| **Backend API (`services/backend`)** | Python (FastAPI) / Node.js, MongoDB | Python 3.11+, MongoDB 7.x+ |
| **AI & Vision (`services/ai-engine`)** | Ollama (`Qwen2.5-VL-3B`), LangChain, ChromaDB, `all-MiniLM-L6-v2`, YOLOv8 | Python 3.11+, [Ollama](https://ollama.com) |
| **Testing (`tests/`)** | Pytest, Jest, Postman, RAGAS, DeepEval | Postman, Python test dependencies |

---

## 🚀 Quick Start

### 1. Clone the Repository
```bash
git clone https://github.com
cd safety-and-machine-operation-guide-assistant
```

### 2. AI & RAG Engine (`services/ai-engine`)
Ensure [Ollama](https://ollama.com) is installed and pull the selected Vision-Language Model (`Qwen2.5-VL-3B`) before starting the AI service:
```bash
ollama pull qwen2.5vl:3b

cd services/ai-engine
python -m venv .venv
# Windows: .venv\Scripts\activate | macOS/Linux: source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
python main.py
```
> **Note:** Trained YOLOv8 weights (`.pt`) and raw Oil Purifier datasets are stored in Google Drive / Roboflow (not committed to Git). Place your local `.pt` file inside `services/ai-engine/weights/` before running.

### 3. Backend Server (`services/backend`)
```bash
cd services/backend
python -m venv .venv
# Windows: .venv\Scripts\activate | macOS/Linux: source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
uvicorn main:app --reload
```

### 4. Client Applications (`apps/`)

#### 📱 Mobile App (Flutter)
```bash
cd apps/mobile
flutter pub get
flutter run
```

#### 🌐 Super Admin Web Portal (React)
```bash
cd apps/web
cp .env.example .env
npm install
npm run dev
```

#### 🖥️ Ship Central Computer UI (Python)
```bash
cd apps/desktop
python -m venv .venv
# Windows: .venv\Scripts\activate | macOS/Linux: source .venv/bin/activate
pip install -r requirements.txt
python main.py
```

---

## 👥 Team Roles & Configuration Ownership (Group 37)

Per the **SMOGA Configuration Management Plan (Section 2.1 & Table 4)**, repository responsibilities are assigned as follows:

| Role | Team Member | Primary Repository Scope |
| :--- | :--- | :--- |
| **Project Manager** | Mr. A. M. D. B. Atapattu | Baselines, Release Tags (`SMOGA_VX.X.X`), `docs/` |
| **Business Analyst** | Ms. K. A. P. R. Edirisingha | DSRS traceability, `docs/`, `shared/api-spec/` |
| **Software Developer** | Mr. H. Kodikara | `apps/mobile/`, `apps/web/`, `apps/desktop/`, `services/backend/` |
| **AI Engineer** | Mr. K. K. L. M. Geethan | `services/ai-engine/`, `shared/db-schemas/` (RAG, VLM & YOLOv8) |
| **QA Engineer** | Ms. H. P. R. N. Wickramasinghe | `tests/integration/`, `tests/ai-eval/`, CM Audit verification |

---

## 🤝 Git & Configuration Management Workflow

To pass **CM Audits (#03 – #07)** and maintain baseline integrity (`BL1.00+`):

1. **Branching**: Never push directly to `main`. Branch off `main` using clear prefixes:
   * `feat/mobile-<feature>` | `feat/web-<feature>` | `feat/desktop-<feature>`
   * `feat/backend-<feature>` | `feat/ai-<feature>`
   * `fix/<module>-<bug>` | `test/<module>-<suite>`
2. **Scoped Commits**: Follow Conventional Commits mapped to Configuration Items:
   * `feat(mobile): add offline safety procedure viewer`
   * `feat(ai-engine): integrate Qwen2.5-VL-3B with Chroma RAG`
   * `fix(backend): resolve VSAT sync queue retry logic`
   * `test(ai-eval): add RAGAS accuracy benchmarks for oil purifier`
3. **Pull Requests & Baselines**: All changes require a Pull Request reviewed by the module owner defined in `.github/CODEOWNERS`. Approved releases are tagged using `SMOGA_V<Major>.<Minor>.<Patch>`.

---

## ⚠️ Safety Disclaimer

SMOGA is designed strictly as a **decision-support tool** to assist qualified marine engineers by retrieving approved technical manuals and safety procedures. It does not replace certified engineering judgment, official manufacturer manuals, or International Maritime Organization (IMO) / company safety protocols.
