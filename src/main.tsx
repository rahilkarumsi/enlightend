import { StrictMode } from "react";
import { createRoot } from "react-dom/client";
import { createBrowserRouter, RouterProvider } from "react-router-dom";
import "./index.css";
import { AuthProvider } from "./auth.tsx";
import { RequireAuth, RedirectIfAuthed } from "./components/RouteGuards.tsx";
import App from "./App.tsx";
import Landing from "./pages/Landing.tsx";
import Login from "./pages/Login.tsx";
import Signup from "./pages/Signup.tsx";
import Profile from "./pages/Profile.tsx";
import Home from "./pages/Home.tsx";
import CollectionDetail from "./pages/CollectionDetail.tsx";
import StoryDetail from "./pages/StoryDetail.tsx";
import ChapterReader from "./pages/ChapterReader.tsx";
import CharacterPage from "./pages/CharacterPage.tsx";
import Journey from "./pages/Journey.tsx";
import Quizzes from "./pages/Quizzes.tsx";
import Quiz from "./pages/Quiz.tsx";
import Journal from "./pages/Journal.tsx";
import Sadhana from "./pages/Sadhana.tsx";

// A data router (rather than plain <BrowserRouter>) is required for
// react-router's `viewTransition` prop to actually wrap navigations in
// document.startViewTransition() — it's a no-op in declarative mode.
const router = createBrowserRouter([
  {
    element: <RedirectIfAuthed />,
    children: [
      { path: "/welcome", element: <Landing /> },
      { path: "/login", element: <Login /> },
      { path: "/signup", element: <Signup /> },
    ],
  },
  {
    element: <RequireAuth />,
    children: [
      {
        element: <App />,
        children: [
          { path: "/", element: <Home /> },
          { path: "/library/:epicSlug", element: <CollectionDetail /> },
          { path: "/journey", element: <Journey /> },
          { path: "/journal", element: <Journal /> },
          { path: "/sadhana", element: <Sadhana /> },
          { path: "/quizzes", element: <Quizzes /> },
          { path: "/quizzes/:storyId", element: <Quiz /> },
          { path: "/story/:storyId", element: <StoryDetail /> },
          {
            path: "/story/:storyId/chapter/:chapterId",
            element: <ChapterReader />,
          },
          { path: "/character/:characterId", element: <CharacterPage /> },
          { path: "/profile", element: <Profile /> },
        ],
      },
    ],
  },
]);

createRoot(document.getElementById("root")!).render(
  <StrictMode>
    <AuthProvider>
      <RouterProvider router={router} />
    </AuthProvider>
  </StrictMode>,
);
