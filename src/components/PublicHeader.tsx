import { Link } from "react-router-dom";

export default function PublicHeader() {
  return (
    <div className="public-header-wrap">
      <header className="public-header">
        <Link to="/welcome" className="public-header-mark" viewTransition>
          enlightend
        </Link>
        <nav className="public-header-actions">
          <Link to="/login" className="public-header-signin" viewTransition>
            Sign in
          </Link>
          <Link to="/signup" className="button-primary public-header-cta" viewTransition>
            Create an account
          </Link>
        </nav>
      </header>
    </div>
  );
}
