import { NavLink, Route, Routes } from "react-router-dom";
import Home from "./pages/Home";
import StoryDetail from "./pages/StoryDetail";
import ChapterReader from "./pages/ChapterReader";
import CharacterPage from "./pages/CharacterPage";
import Journey from "./pages/Journey";

function App() {
  return (
    <>
      <nav className="app-nav">
        <NavLink to="/" end>
          Library
        </NavLink>
        <NavLink to="/journey">My Journey</NavLink>
      </nav>
      <Routes>
        <Route path="/" element={<Home />} />
        <Route path="/journey" element={<Journey />} />
        <Route path="/story/:storyId" element={<StoryDetail />} />
        <Route
          path="/story/:storyId/chapter/:chapterId"
          element={<ChapterReader />}
        />
        <Route path="/character/:characterId" element={<CharacterPage />} />
      </Routes>
    </>
  );
}

export default App;
