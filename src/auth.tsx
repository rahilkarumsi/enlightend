import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useState,
  type ReactNode,
} from "react";
import { api, ApiError } from "./api";
import type { TextSize, Theme, User } from "./types";

const THEME_STORAGE_KEY = "enlightend-theme";

// Keeps the <html data-theme> attribute (and its localStorage cache, which
// the anti-flash inline script in index.html reads before React even
// mounts) in sync with whatever theme is currently authoritative.
function applyTheme(theme: Theme | undefined) {
  if (theme === "dark") {
    document.documentElement.dataset.theme = "dark";
    localStorage.setItem(THEME_STORAGE_KEY, "dark");
  } else {
    delete document.documentElement.dataset.theme;
    localStorage.removeItem(THEME_STORAGE_KEY);
  }
}

interface AuthContextValue {
  user: User | null;
  loading: boolean;
  signup: (email: string, password: string, displayName: string) => Promise<void>;
  login: (email: string, password: string) => Promise<void>;
  logout: () => Promise<void>;
  updateProfile: (updates: {
    displayName?: string;
    avatar?: string;
    theme?: Theme;
    textSize?: TextSize;
  }) => Promise<void>;
  changePassword: (currentPassword: string, newPassword: string) => Promise<void>;
}

const AuthContext = createContext<AuthContextValue | null>(null);

export function AuthProvider({ children }: { children: ReactNode }) {
  const [user, setUser] = useState<User | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    api
      .me()
      .then((res) => {
        setUser(res.user);
        applyTheme(res.user.theme);
      })
      .catch(() => {
        setUser(null);
        applyTheme(undefined);
      })
      .finally(() => setLoading(false));
  }, []);

  const signup = useCallback(async (email: string, password: string, displayName: string) => {
    const res = await api.signup(email, password, displayName);
    setUser(res.user);
    applyTheme(res.user.theme);
  }, []);

  const login = useCallback(async (email: string, password: string) => {
    const res = await api.login(email, password);
    setUser(res.user);
    applyTheme(res.user.theme);
  }, []);

  const logout = useCallback(async () => {
    await api.logout().catch(() => {});
    setUser(null);
    applyTheme(undefined);
  }, []);

  const updateProfile = useCallback(
    async (updates: {
      displayName?: string;
      avatar?: string;
      theme?: Theme;
      textSize?: TextSize;
    }) => {
      const res = await api.updateProfile(updates);
      setUser(res.user);
      applyTheme(res.user.theme);
    },
    [],
  );

  const changePassword = useCallback(async (currentPassword: string, newPassword: string) => {
    await api.changePassword(currentPassword, newPassword);
  }, []);

  return (
    <AuthContext.Provider
      value={{ user, loading, signup, login, logout, updateProfile, changePassword }}
    >
      {children}
    </AuthContext.Provider>
  );
}

export function useAuth() {
  const ctx = useContext(AuthContext);
  if (!ctx) throw new Error("useAuth must be used within AuthProvider");
  return ctx;
}

export { ApiError };
