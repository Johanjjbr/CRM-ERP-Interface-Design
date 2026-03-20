# Agent Instructions

This document outlines the structure and technologies of the CRM/ERP Interface Design project.

## Project Overview

This is a web-based CRM/ERP interface built with React and Vite. It features a rich user interface with a variety of components for managing clients, network configurations, finances, and more. The styling is handled by Tailwind CSS.

## Technologies

- **Framework:** React 18
- **Build Tool:** Vite
- **Styling:** Tailwind CSS, PostCSS
- **UI Components:**
  - Radix UI
  - Material UI
  - lucide-react (icons)
- **Routing:** React Router
- **Forms:** React Hook Form

## Project Structure

The main application logic is located in the `src` directory.

- `src/main.tsx`: The entry point of the application.
- `src/app/App.tsx`: The root component of the application.
- `src/app/routes.tsx`: Defines the application's routes.
- `src/app/components`: Contains the various UI components, organized by feature.
- `src/app/pages`: Contains the main pages of the application.
- `src/styles`: Contains the global styles for the application.

## Development

To run the application in development mode, use the following command:

```bash
npm run dev
```

To build the application for production, use the following command:

```bash
npm run build
```
