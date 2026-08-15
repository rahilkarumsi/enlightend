import { StrictMode } from "react";
import { createRoot } from "react-dom/client";
import { createBrowserRouter, RouterProvider } from "react-router-dom";
import "./index.css";
import App from "./App.tsx";
import Home from "./pages/Home.tsx";
import StoryDetail from "./pages/StoryDetail.tsx";
import ChapterReader from "./pages/ChapterReader.tsx";
import CharacterPage from "./pages/CharacterPage.tsx";
import Journey from "./pages/Journey.tsx";

// A data router (rather than plain <BrowserRouter>) is required for
// react-router's `viewTransition` prop to actually wrap navigations in
// document.startViewTransition() — it's a no-op in declarative mode.
const router = createBrowserRouter([
  {
    element: <App />,
    children: [
      { path: "/", element: <Home /> },
      { path: "/journey", element: <Journey /> },
      { path: "/story/:storyId", element: <StoryDetail /> },
      {
        path: "/story/:storyId/chapter/:chapterId",
        element: <ChapterReader />,
      },
      { path: "/character/:characterId", element: <CharacterPage /> },
    ],
  },
]);

createRoot(document.getElementById("root")!).render(
  <StrictMode>
    <RouterProvider router={router} />
  </StrictMode>,
);
