import { useEffect, useRef, useState, type FormEvent, type KeyboardEvent } from "react";
import { api } from "../api";
import { ApiError } from "../auth";
import type { ChatMessage } from "../types";

const PROMPTS = [
  "Why does Hanuman forget his own strength?",
  "What's the difference between the Ramayana and the Mahabharata?",
  "Which stories are in the Devi collection?",
];

export default function ChatWidget() {
  const [open, setOpen] = useState(false);
  const [messages, setMessages] = useState<ChatMessage[]>([]);
  const [input, setInput] = useState("");
  const [status, setStatus] = useState<"idle" | "sending" | "error">("idle");
  const [error, setError] = useState<string | null>(null);

  const inputRef = useRef<HTMLTextAreaElement>(null);
  const listRef = useRef<HTMLDivElement>(null);
  const toggleRef = useRef<HTMLButtonElement>(null);
  const hasOpenedRef = useRef(false);

  // Focus moves into the panel on open and back to the toggle on close —
  // but only once this has actually been opened once, so mounting the
  // widget on page load never steals focus.
  useEffect(() => {
    if (open) {
      hasOpenedRef.current = true;
      inputRef.current?.focus();
    } else if (hasOpenedRef.current) {
      toggleRef.current?.focus();
    }
  }, [open]);

  useEffect(() => {
    if (!open) return;
    const onKeyDown = (e: globalThis.KeyboardEvent) => {
      if (e.key === "Escape") close();
    };
    document.addEventListener("keydown", onKeyDown);
    return () => document.removeEventListener("keydown", onKeyDown);
  }, [open]);

  useEffect(() => {
    listRef.current?.scrollTo({ top: listRef.current.scrollHeight });
  }, [messages, status]);

  const send = async (text: string) => {
    const question = text.trim();
    if (!question || status === "sending") return;

    const next = [...messages, { role: "user" as const, content: question }];
    setMessages(next);
    setInput("");
    setStatus("sending");
    setError(null);

    try {
      const { message } = await api.chat(next);
      setMessages([...next, message]);
      setStatus("idle");
    } catch (err) {
      setError(err instanceof ApiError ? err.message : "Something went wrong. Try again.");
      setStatus("error");
    }
  };

  const onSubmit = (e: FormEvent) => {
    e.preventDefault();
    send(input);
  };

  const onKeyDown = (e: KeyboardEvent<HTMLTextAreaElement>) => {
    if (e.key === "Enter" && !e.shiftKey) {
      e.preventDefault();
      send(input);
    }
  };

  const close = () => setOpen(false);

  return (
    <div className="chat-widget">
      {open && (
        <div className="chat-panel" role="dialog" aria-label="Ask enlightend">
          <header className="chat-panel-header">
            <span className="chat-panel-title">Ask enlightend</span>
            <button
              type="button"
              className="chat-panel-close"
              onClick={close}
              aria-label="Close"
            >
              ×
            </button>
          </header>

          <div className="chat-messages" ref={listRef} role="log" aria-live="polite">
            {messages.length === 0 && (
              <div className="chat-empty">
                <p>
                  Ask about a story, a character, or where to start. This
                  will not remember what you have read, only what you type here.
                </p>
                <div className="chat-prompts">
                  {PROMPTS.map((p) => (
                    <button
                      key={p}
                      type="button"
                      className="chip chat-prompt"
                      onClick={() => send(p)}
                    >
                      {p}
                    </button>
                  ))}
                </div>
              </div>
            )}

            {messages.map((m, i) => (
              <p
                key={i}
                className={
                  "chat-bubble " +
                  (m.role === "user" ? "chat-bubble--user" : "chat-bubble--assistant")
                }
              >
                {m.content}
              </p>
            ))}

            {status === "sending" && (
              <div
                className="chat-bubble chat-bubble--assistant chat-thinking"
                role="status"
                aria-label="Thinking"
              >
                <span className="chat-thinking-dot" />
                <span className="chat-thinking-dot" />
                <span className="chat-thinking-dot" />
              </div>
            )}

            {status === "error" && error && (
              <p className="field-error chat-error" role="alert">
                {error}
              </p>
            )}
          </div>

          <form className="chat-input-row" onSubmit={onSubmit}>
            <label htmlFor="chat-input" className="sr-only">
              Your question
            </label>
            <textarea
              id="chat-input"
              ref={inputRef}
              className="chat-input"
              rows={1}
              placeholder="Ask a question…"
              value={input}
              onChange={(e) => setInput(e.target.value)}
              onKeyDown={onKeyDown}
            />
            <button
              type="submit"
              className="button-primary chat-send"
              disabled={!input.trim() || status === "sending"}
            >
              Ask
            </button>
          </form>
        </div>
      )}

      {!open && (
        <button
          type="button"
          ref={toggleRef}
          className="chat-toggle"
          aria-expanded={false}
          aria-label="Ask enlightend a question"
          onClick={() => setOpen(true)}
        >
          🪔
        </button>
      )}
    </div>
  );
}
