# SERENVIA 2.0 — The Art of Living

A React + Vite concept website for an independent design and lifestyle house. The catalogue contains conceptual product studies; it does not represent verified manufactured stock or real-world availability.

## Run locally (Windows)

1. Install Node.js LTS.
2. Extract this ZIP to a folder.
3. Open that folder in Visual Studio Code (**File → Open Folder**).
4. Open **Terminal → New Terminal** and run:

```powershell
npm.cmd install
npm.cmd run dev
```

5. Open the local address printed by Vite (normally `http://localhost:5173`).

To create a production build:

```powershell
npm.cmd run build
```

## Included

- English-first interface with an EN / TR language switch (saved in the browser).
- Expanded concept catalogue across Art, Feature, Rings, Watches, Fragrance and Living, plus the existing furniture/editorial material.
- Product detail views, local favourites and shopping bag.
- Seasonal edits, Journal, The House, Exhibition, Residence, Archive, Curator, Society and Contact sections.
- Responsive layouts for desktop and mobile.
- Optional Supabase authentication, product data and order-record integration.

## Before public launch

- The displayed catalogue entries are design concepts. Confirm all real products, prices, materials, dimensions, product imagery and availability before presenting anything as for sale.
- Replace placeholder contact details and connect a secure contact service.
- Configure Supabase using `.env.example` and apply `supabase/schema.sql` only after reviewing the schema and access policies.
- The current checkout is not a payment gateway. Connect a payment provider and complete legal, privacy, consumer-rights and security reviews before accepting payments or personal data.
- Analytics, stock, shipping, returns and admin permissions require production configuration.

## Environment

Copy `.env.example` to `.env` and enter your Supabase project URL and public anon/publishable key if you want to enable the optional backend. Never place a Supabase service-role key in frontend code.


## Publish with GitHub Pages

This project includes a GitHub Actions workflow for GitHub Pages. Create a **public** GitHub repository named `serenvia-premium`, upload the contents of this project to the repository root, and push them to the `main` branch. In the repository, open **Settings → Pages** and set **Build and deployment → Source** to **GitHub Actions**. The workflow builds the site and deploys it automatically.

The expected public address is `https://YOUR-GITHUB-USERNAME.github.io/serenvia-premium/`. The build also creates a `404.html` fallback and uses the repository base path so client-side pages can be opened and refreshed on GitHub Pages.

## Current preview limitations

- Product entries are clearly labelled concept studies, not verified inventory. Prices are illustrative and must not be treated as live offers.
- Shopping bag and favourites are browser-local previews. No payment is collected.
- Account, order records and administrator features require a configured Supabase project, schema, access policies and admin role.
- The contact form is a preview and does not transmit messages. The displayed contact address is a placeholder.
- Visitor analytics, live stock, shipping, returns, membership community features and payment processing are not connected.
- The EN / TR switch is present, but not every content block on every page has a complete Turkish translation yet.
