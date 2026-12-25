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
│   ├── pull_request_template.md      # PR checklist for FR traceability & CM baselines
│   └── workflows/                    # Path-filtered CI pipelines
│
├── apps/                             # Presentation Layer
│   ├── mobile/                       # Flutter (Marine Engineer & Chief Engineer)
│   ├── web/                          # React portal (Super Admin, shore-based)
│   └── desktop/                      # Python UI (Ship Central Computer)
│
├── services/                         # Business & Intelligence Layers
│   ├── backend/                      # FastAPI
│   │   ├── app/
│   │   │   ├── api/                  # REST routes
│   │   │   ├── auth/                 # Authentication & RBAC roles
│   │   │   ├── sync/                 # Ship-to-shore sync & conflict handling
│   │   │   ├── models/               # Data & domain models
│   │   │   └── core/                 # Config, logging, DB connection
│   │   └── tests/                    # Backend unit tests
│   └── ai-engine/
│       ├── ingestion/                # Manual parsing, chunking, embedding
│       ├── rag/                      # Retrieval, prompts, LangChain chains
│       ├── vision/                   # YOLOv8 & Qwen2.5-VL inference
│       ├── guardrails/               # Safety checks, citations, refusal rules
│       ├── models/                   # Manifest only (weights git-ignored)
│       └── tests/                    # AI engine unit tests
│
├── shared/                           # Cross-Platform Contracts
│   ├── api-spec/                     # OpenAPI (source of truth for clients)
│   ├── db-schemas/                   # MongoDB & Chroma schemas
│   ├── sync-contracts/               # Sync payloads & versioning
│   └── assets/                       # Logos, icons, branding
│
├── data/
│   └── manifests/                    # Manual versions, sources, checksums
│
├── infra/
│   ├── docker/                       # Container configurations
│   ├── ship/                         # Offline onboard deployment
│   └── shore/                        # Central shore deployment
│
├── tests/                            # Cross-component tests only
│   ├── integration/                  # Postman & API integration
│   ├── e2e/                          # Includes offline and reconnect scenarios
│   └── ai-eval/                      # RAGAS, DeepEval, Oil Purifier datasets
│
├── scripts/                          # Setup, seeding, client generation
├── docs/                             # Architecture, DSRS, CM Plan
├── .env.example                      # Root environment template
├── .gitignore                        # Ignore rules (Dart, Python, Node, AI weights, ChromaDB)
├── CHANGELOG.md                      # Version & baseline release history
└── README.md                         # Root project overview and setup guide
```

---

## 🛠️ Tech Stack & Prerequisites

| Component | Technologies | Prerequisites |
| :--- | :--- | :--- |
| **Mobile App (`apps/mobile`)** | Flutter, Dart | Flutter SDK 3.x+, Android Studio / Xcode |
| **Web Portal (`apps/web`)** | React, Vite / Node.js | Node.js 20 LTS+, `npm` or `pnpm` |
| **Desktop App (`apps/desktop`)** | Python | Python 3.11+ |
| **Backend API (`services/backend`)** | Python (FastAPI), MongoDB | Python 3.11+, MongoDB 7.x+ |
| **AI & Vision (`services/ai-engine`)** | Ollama (`Qwen2.5-VL-3B`), LangChain, ChromaDB, `all-MiniLM-L6-v2`, YOLOv8 | Python 3.11+, [Ollama](https://ollama.com) |
| **Infrastructure (`infra/`)** | Docker, Docker Compose | Docker Engine 24+ |
| **Testing (`tests/`)** | Pytest, Jest, Postman, RAGAS, DeepEval | Postman, Python test dependencies |

---

## 🚀 Quick Start

### 1. Clone & Configure Environment
```bash
git clone https://github.com
cd safety-and-machine-operation-guide-assistant
cp .env.example .env
```

### 2. AI & RAG Engine (`services/ai-engine`)
Ensure [Ollama](https://ollama.com) is installed and pull the Vision-Language Model (`Qwen2.5-VL-3B`) before starting the AI service:
```bash
ollama pull qwen2.5vl:3b

cd services/ai-engine
python -m venv .venv
# Windows: .venv\Scripts\activate | macOS/Linux: source .venv/bin/activate
pip install -r requirements.txt
python main.py
```
> **Note:** Model manifests are tracked in `services/ai-engine/models/` and manual checksums in `data/manifests/`. Binary YOLOv8 weights (`.pt`) and raw Oil Purifier datasets are stored in Google Drive / Roboflow (git-ignored) and must be placed locally before running vision inference.

### 3. Backend Server (`services/backend`)
```bash
cd services/backend
python -m venv .venv
# Windows: .venv\Scripts\activate | macOS/Linux: source .venv/bin/activate
pip install -r requirements.txt
uvicorn app.main:app --reload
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

### 5. Running Tests
* **Backend Unit Tests**: `cd services/backend && pytest`
* **AI Engine Unit Tests**: `cd services/ai-engine && pytest`
* **Cross-Component & AI Evaluation**: Run integration, offline E2E, and `RAGAS`/`DeepEval` suites from `tests/`.

---

## 👥 Team Roles & Configuration Ownership (Group 37)

Per the **SMOGA Configuration Management Plan (Section 2.1 & Table 4)**, repository responsibilities are assigned as follows:

| Role | Team Member | Primary Repository Scope |
| :--- | :--- | :--- |
| **Project Manager** | Mr. A. M. D. B. Atapattu | Baselines, Release Tags (`SMOGA_VX.X.X`), `CHANGELOG.md`, `infra/`, `docs/` |
| **Business Analyst** | Ms. K. A. P. R. Edirisingha | DSRS traceability, `docs/`, `shared/api-spec/`, `shared/sync-contracts/` |
| **Software Developer** | Mr. H. Kodikara | `apps/mobile/`, `apps/web/`, `apps/desktop/`, `services/backend/`, `scripts/` |
| **AI Engineer** | Mr. K. K. L. M. Geethan | `services/ai-engine/`, `shared/db-schemas/`, `data/manifests/` |
| **QA Engineer** | Ms. H. P. R. N. Wickramasinghe | `tests/integration/`, `tests/e2e/`, `tests/ai-eval/`, CM Audit verification |

---

## 🤝 Git & Configuration Management Workflow

To pass **CM Audits (#03 – #07)** and maintain baseline integrity (`BL1.00+`):

1. **Branching**: Never push directly to `main`. Branch off `main` using issue-linked prefixes:
   * `feat/<scope>-FRxx-<short-slug>` (e.g., `feat/backend-FR03-jwt-login-api`)
   * `fix/<scope>-#<issue>-<short-slug>`
   * `test/<scope>-#<issue>-<short-slug>`
   * `docs/<scope>-#<issue>-<short-slug>`
2. **Scoped Commits**: Follow Conventional Commits mapped to Configuration Items:
   * `feat(mobile): add offline safety procedure viewer (FR12)`
   * `feat(ai-engine): add safety citation guardrails for purifier queries (FR09)`
   * `fix(backend): resolve VSAT sync conflict retry logic (FR23)`
   * `test(e2e): add offline LAN reconnect scenario`
3. **Pull Requests & Releases**: Complete `.github/pull_request_template.md` on every PR and obtain review from the module owner in `.github/CODEOWNERS`. Approved releases are documented in `CHANGELOG.md` and tagged `SMOGA_V<Major>.<Minor>.<Patch>`.

---

## ⚠️ Safety Disclaimer

SMOGA is designed strictly as a **decision-support tool** to assist qualified marine engineers by retrieving approved technical manuals and safety procedures. It does not replace certified engineering judgment, official manufacturer manuals, or International Maritime Organization (IMO) / company safety protocols.
