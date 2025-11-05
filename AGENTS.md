# AGENTS.md

## Build/Lint/Test Commands
- **Build all**: `npm run build`
- **Build frontend**: `cd src/icp_web3_game_frontend && npm run build`
- **Build backend**: `dfx build`
- **Deploy canisters**: `dfx deploy`
- **Start dev server**: `npm start` (frontend) or `cd src/icp_web3_game_frontend && npm run start`
- **Format code**: `cd src/icp_web3_game_frontend && npm run format`
- **Run tests**: `npm test` (uses vitest)
- **Run single test**: `npx vitest run path/to/test.js`
- **Lint**: No dedicated lint command; use prettier for formatting

## Code Style Guidelines
- **Imports**: Group by type (external libs, then local); use named imports for DFINITY modules
- **Formatting**: Use prettier; 2-space indentation; semicolons required
- **Types**: Use TypeScript for frontend; define Motoko types as `public type Name = {...}`
- **Naming**: camelCase for variables/functions, PascalCase for classes/types, UPPER_CASE for constants
- **Error Handling**: Use Result types in Motoko; try/catch in JS with descriptive messages
- **Comments**: Minimal; explain complex logic only; no TODOs in production code
- **Security**: Never log secrets; validate all inputs; use secure randomness (not Time.now())
- **Motoko**: Import from "mo:base/"; use HashMap for storage; handle upgrades with stable vars
- **JS**: Use lit-html for rendering; async/await for promises; no global state without context

No Cursor or Copilot rules found.