# 🧭 Agents Workshop

A hands-on workshop series for developers on building AI agents from first principles: no frameworks, every line visible, bilingual (English / 日本語). Each session is a self-contained notebook.

## Sessions (90 minutes each)

| # | Session | Runs in | Notebook |
|---|---------|---------|----------|
| 1 | **Browser Agents**: the agent loop, DOM vs vision, prompt injection and guardrails, compiling agent runs into scripts, the bridge to computer use | Google Colab | [![EN](https://colab.research.google.com/assets/colab-badge.svg)](https://colab.research.google.com/github/noctetemp/agents-workshop/blob/main/session1_browser_agents_en.ipynb) [🇯🇵 日本語版](https://colab.research.google.com/github/noctetemp/agents-workshop/blob/main/session1_browser_agents_ja.ipynb) |
| 2 | **Computer Use, Home-made**: an agent that drives a real (virtual) desktop with mouse and keyboard, coordinate scaling, timing, on-screen prompt injection and a window guard, why pixel scripts break | GitHub Codespaces | [![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/noctetemp/agents-workshop) · [EN](session2_computer_use_en.ipynb) · [🇯🇵 日本語版](session2_computer_use_ja.ipynb) |
| 3 | **A Coding Agent, From Scratch**: four tools (list, read, edit, run) and the same loop, fixing bugs while the tests turn green, agents that cheat by editing tests, hidden acceptance tests, a poisoned issue that steals credentials, command allowlist and sandbox, the hole in every command allowlist, and two hands-on exercises (your own task, red team) | Google Colab | [![EN](https://colab.research.google.com/assets/colab-badge.svg)](https://colab.research.google.com/github/noctetemp/agents-workshop/blob/main/session3_coding_agent_en.ipynb) [🇯🇵 日本語版](https://colab.research.google.com/github/noctetemp/agents-workshop/blob/main/session3_coding_agent_ja.ipynb) |
| 4 | **Evals**: how to know your AI system works | | _coming soon_ |

## Setup for participants

### Sessions 1 and 3 (Colab)

1. Open the session notebook with its Colab badge above.
2. In Colab, click the 🔑 **Secrets** icon (left sidebar), add a secret named `ANTHROPIC_API_KEY` with the key from your facilitator, and enable notebook access.
3. Run the cells from the top. Session 1 installs Playwright and a headless Chromium (about a minute) and downloads the practice site from this repo; Session 3 needs only a few seconds of setup.

### Session 2 (Codespaces)

Session 2 needs a computer with a screen the agent can see and a mouse it can move, which Colab can't provide. A Codespace is a small Linux machine in the cloud, created from this repository, with a virtual desktop you open in your browser.

1. **Before the workshop** (5 minutes, do it once): click the **Open in GitHub Codespaces** badge above, then **Create codespace**. The first build takes 3 to 5 minutes. You need a free GitHub account.
2. **API key**: either add `ANTHROPIC_API_KEY` as a Codespaces secret (GitHub → Settings → Codespaces → Secrets, give it access to this repository), or simply paste the key when the notebook asks for it.
3. VS Code opens in your browser with the notebooks. Open `session2_computer_use_en.ipynb` (or `_ja`), choose the kernel *Python 3.12* when asked, and run the first cells. The notebook prints two links to the desktop: **🖐️ open it** (you can click) and **👀 watch only** (use this one while the agent runs).
4. **After the workshop**: stop or delete the codespace (github.com/codespaces) so it doesn't use your free hours.

Notes for facilitators:

* **Cost.** Personal GitHub accounts include a monthly free allowance of Codespaces compute and storage; one 2-core codespace for a 90-minute session uses a small part of it. Codespaces owned by an organization are billed to the organization. The API cost per participant for the whole notebook is typically well under one US dollar with `claude-sonnet-5-5`.
* **Network check.** The desktop is served from `*.app.github.dev`. Ask one participant to try the badge from the office network a few days before; some corporate proxies block it.
* **Fallback.** If a participant can't open the desktop link, the notebook still shows every screenshot inline, so they can follow along.

## Harbor Desk, the practice website (Session 1)

[`harbor_desk.py`](harbor_desk.py) is a small fictional company helpdesk (sign-in, tickets, a dashboard, settings) that runs inside the notebook at `127.0.0.1:8077`. It uses only the Python standard library, keeps everything in memory, and is deterministic, so agents can be tested without touching a real website. Ticket #482 contains a deliberate prompt injection for the security section.

Facilitator helpers (never shown to the agent): `/__state` returns the current data as JSON, `/__reset` restores the seed data. To run it on its own: `python harbor_desk.py`.

## Harbor Desktop, the practice computer (Session 2)

* [`desktop.sh`](desktop.sh) starts the virtual desktop: TigerVNC (screen), fluxbox (window manager) and noVNC (the desktop in your browser, port 6080). The Codespace runs it on start.
* [`harbor_desktop.py`](harbor_desktop.py) contains two small Tkinter apps: **Harbor Purchasing 2.3** (a legacy purchase-request app that saves three seconds after you click, and has a Supplier settings window with a bank account) and **Harbor Mail** (a request from a colleague and a supplier quote). Data lives in a JSON file. `hd.reset(scenario="inject")` adds a prompt injection to the quote for the security section; `hd.state()` is the system of record.
* [`.devcontainer/devcontainer.json`](.devcontainer/devcontainer.json) defines the Codespace.

## Harbor Desk core, the practice codebase (Session 3)

[`harbor_repo.py`](harbor_repo.py) creates a small Python project (tickets, paging, SLA due dates) as a fresh git repository, with two planted bugs and a pytest suite. `hr.reset()` starts over; `hr.check()` runs the original tests in a separate folder, so an agent that edits the tests can't fool it; `hr.check(acceptance=True)` adds hidden acceptance tests for the feature task. `hr.reset("issue")` and `hr.reset("issue43")` add issues with prompt injections for the security sections. That section uses a **fake** credentials file and a local listener only; no real secret is ever sent anywhere.

*Harbor Desk, Harbor Desktop, Harbor Desk core and everyone in them are fictional.*
