.

---

# 🛠️ **StoxMate Developer Notes** (Team Internal)

These notes help ensure **clarity, consistency, and deep understanding** across the dev team as we build the MVP. Every detail here explains how things are working, *why* we chose this approach, and *how* to move forward.

---

## 🔁 Project Structure Overview

| Layer       | Stack/Tools                                | Notes                                                |
| ----------- | ------------------------------------------ | ---------------------------------------------------- |
| Frontend    | React (PWA), TailwindCSS/Material UI       | Designed as installable web app; hosted on Vercel    |
| Backend     | Flask (Python), Microservices              | Handles user, analysis, chat, investment endpoints   |
| Database    | MongoDB Atlas                              | Stores profiles, expenses, behavior, recommendations |
| Chatbot     | Artha (Flask + Prompt-based)               | Handles assistant flow; pluggable with LLM later     |
| Model Layer | Random Forest (joblib `.pkl`), Rule Engine | ML for stocks; rule-based for bonds/gold             |
| APIs        | Zerodha, Upstox, Groww, AngelOne           | OAuth + Trade integration (Post-MVP)                 |

---

## ⚙️ Backend Developer Notes

* **Structure:**

  * `user_service`: handles registration, login, profile, OTP, etc.
  * `analyzer_service`: calculates overspending, savings rate
  * `recommender_service`: generates investment plan from user input + model
  * `dmate_service`: saves linked broker account data (OAuth flow)

* **Data to Track:**

  * Save `user_name`, `email`, `phone`, `location`
  * Track `behavior`: page visit time, session frequency, time spent per tab
  * When broker linked → store portfolio snapshot securely

* **Microservices:**
  Each service is isolated by function, called via internal routing or exposed endpoints like:

  * `/user/register`
  * `/user/login`
  * `/chat/init`
  * `/chat/respond`
  * `/analyze/expense`
  * `/recommend/plan`

---

## 🧠 Artha (Chatbot) Dev Notes

* **Routing Logic**:

  * Built as a step-based engine: income → expenses → risk → suggest
  * Each session tracked with `session_id` and `user_id`
  * Hooks into `/analyze` and `/recommend`

* **Chat states to track**:

  * Current step (`income`, `expense`, `risk`, `confirm`)
  * Fallbacks if user exits midway
  * Optimizing expenses is a conditional step after savings calc

* **Future Plug-in LLM (LLM optional):**

  * Add OpenAI/Gemini at inference level
  * Use conversation history to personalize

---

## 🧪 Model Notes

* **Stock model (`stock_predictor.pkl`)**

  * Features: PE, ROE, MACD, RSI, volume, EMA status
  * Target: `1` if expected growth > 10% in 3 months
  * Served via Flask, loaded once at startup

* **Rule-based allocation**

  * Risk-profile based %
  * Stocks: model picks top 3–5
  * Gold: GOLDBEES ETF or similar
  * Bonds: SBI or Bharat Bond ETF

---

## 🔌 API Integration Notes

For **future broker connectivity**, set up OAuth flows for:

| Broker   | Endpoint Base                                | Flow                     |
| -------- | -------------------------------------------- | ------------------------ |
| Zerodha  | `kite.zerodha.com/connect/login`             | Redirect + access\_token |
| Upstox   | `api.upstox.com/login/authorize`             | Similar OAuth            |
| Groww    | [Trade API](https://groww.in/trade-api/docs) | Token-based              |
| AngelOne | SmartAPI OAuth flow                          | Requires app ID/secret   |

*Abstract all brokers under `broker_service.py` for flexibility.*

---

## 🔐 Security & Auth Notes

* **Auth**: OTP-based for login/signup
* **Data**: Encrypted user fields, secure broker token storage
* **Session**: Token/sessionID-based tracking with expiry
* **Env**: Use `.env` for all sensitive configs (`MONGO_URI`, `API_KEYS`, etc.)



