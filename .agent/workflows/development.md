---
description: How to run the Garage Guru development server
---

# Garage Guru Development Workflow

## Setup (First Time)
1. Navigate to the web-app directory:
   ```bash
   cd web-app
   ```

2. Install dependencies:
   ```bash
   npm install
   ```

3. Create a `.env` file in `web-app/` with your Google Gemini API key:
   ```
   VITE_GEMINI_API_KEY=your_api_key_here
   ```

## Running the Development Server
// turbo
1. Start the development server:
   ```bash
   cd web-app && npm run dev
   ```

2. Open the displayed local URL (usually http://localhost:5173) in your browser

## Building for Production
1. Create production build:
   ```bash
   cd web-app && npm run build
   ```

2. Preview production build:
   ```bash
   cd web-app && npm run preview
   ```

## Features to Test
- Dashboard with job status cards
- Create new job cards (both standard and quick bill modes)
- AI auto-suggest for repairs (requires Gemini API key)
- Inventory management (Spares, Lubes, Services)
- Cashbook entries
- Invoice generation with different statuses
- Mechanic copy view
- Backup/Restore functionality
