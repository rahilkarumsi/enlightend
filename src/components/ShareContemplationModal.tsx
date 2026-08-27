import { useEffect, useRef, useState } from "react";

export interface ContemplationShareData {
  title: string;
  source?: string;
  devanagari?: string;
  iast?: string;
  quote: string;
  storyTitle?: string;
}

interface Props {
  isOpen: boolean;
  onClose: () => void;
  data: ContemplationShareData;
}

export default function ShareContemplationModal({ isOpen, onClose, data }: Props) {
  const [theme, setTheme] = useState<"parchment" | "sanctuary">("parchment");
  const [copyStatus, setCopyStatus] = useState<string | null>(null);
  const canvasRef = useRef<HTMLCanvasElement | null>(null);

  // Render canvas whenever data or theme changes
  useEffect(() => {
    if (!isOpen) return;
    const canvas = canvasRef.current;
    if (!canvas) return;
    const ctx = canvas.getContext("2d");
    if (!ctx) return;

    // High-resolution square format (1080x1080)
    const size = 1080;
    canvas.width = size;
    canvas.height = size;

    const isDark = theme === "sanctuary";
    const bg = isDark ? "#17110b" : "#faf6ee";
    const border = isDark ? "#b8741a" : "#7a2e2e";
    const textPrimary = isDark ? "#f3ede2" : "#17110b";
    const textSecondary = isDark ? "#cbbfae" : "#5a4d41";
    const accent = isDark ? "#e59e38" : "#b8741a";

    // 1. Fill Background
    ctx.fillStyle = bg;
    ctx.fillRect(0, 0, size, size);

    // Subtle inner background glow for sanctuary
    if (isDark) {
      const grad = ctx.createRadialGradient(size / 2, size / 2, 80, size / 2, size / 2, 600);
      grad.addColorStop(0, "rgba(184, 116, 26, 0.08)");
      grad.addColorStop(1, "rgba(0, 0, 0, 0)");
      ctx.fillStyle = grad;
      ctx.fillRect(0, 0, size, size);
    }

    // 2. Borders & Corner Accents
    const inset = 48;
    ctx.strokeStyle = border;
    ctx.lineWidth = 3;
    ctx.strokeRect(inset, inset, size - inset * 2, size - inset * 2);

    ctx.lineWidth = 1;
    ctx.strokeStyle = accent;
    ctx.strokeRect(inset + 12, inset + 12, size - (inset + 12) * 2, size - (inset + 12) * 2);

    // Corner decorative diamonds
    const corners = [
      [inset + 12, inset + 12],
      [size - (inset + 12), inset + 12],
      [inset + 12, size - (inset + 12)],
      [size - (inset + 12), size - (inset + 12)],
    ];
    ctx.fillStyle = accent;
    for (const [cx, cy] of corners) {
      ctx.beginPath();
      ctx.arc(cx, cy, 5, 0, Math.PI * 2);
      ctx.fill();
    }

    // 3. Brand Header
    ctx.fillStyle = accent;
    ctx.font = "bold 24px 'Inter', sans-serif";
    ctx.textAlign = "center";
    ctx.letterSpacing = "4px";
    ctx.fillText("🪔  E N L I G H T E N D", size / 2, 130);

    ctx.fillStyle = textSecondary;
    ctx.font = "italic 20px 'Charter', Georgia, serif";
    ctx.letterSpacing = "1px";
    ctx.fillText("Hindu Sacred Stories, Told in Full", size / 2, 165);

    // Divider Line
    ctx.strokeStyle = isDark ? "rgba(255,255,255,0.12)" : "rgba(0,0,0,0.1)";
    ctx.lineWidth = 1;
    ctx.beginPath();
    ctx.moveTo(inset + 80, 200);
    ctx.lineTo(size - (inset + 80), 200);
    ctx.stroke();

    // 4. Source & Title
    let currentY = 250;
    if (data.source) {
      ctx.fillStyle = accent;
      ctx.font = "600 20px 'Inter', sans-serif";
      ctx.letterSpacing = "2px";
      ctx.fillText(data.source.toUpperCase(), size / 2, currentY);
      currentY += 40;
    }

    ctx.fillStyle = textPrimary;
    ctx.font = "bold 32px 'Charter', Georgia, serif";
    ctx.letterSpacing = "0px";
    ctx.fillText(data.title, size / 2, currentY);
    currentY += 55;

    // 5. Devanagari (if shloka)
    if (data.devanagari) {
      ctx.fillStyle = accent;
      ctx.font = "500 32px 'Noto Serif Devanagari', serif";
      const devLines = data.devanagari.split("\n");
      for (const line of devLines) {
        ctx.fillText(line, size / 2, currentY);
        currentY += 48;
      }
      currentY += 15;
    }

    // 6. IAST (if provided)
    if (data.iast) {
      ctx.fillStyle = textSecondary;
      ctx.font = "italic 22px 'Charter', Georgia, serif";
      const iastLines = data.iast.split("\n");
      for (const line of iastLines) {
        ctx.fillText(line, size / 2, currentY);
        currentY += 34;
      }
      currentY += 25;
    }

    // 7. Main Quote / Teaching (Word Wrapped)
    ctx.fillStyle = textPrimary;
    ctx.font = "normal 26px 'Charter', Georgia, serif";
    const maxWidth = size - inset * 2 - 140;
    const words = `"${data.quote}"`.split(" ");
    let line = "";
    const lines: string[] = [];

    for (const w of words) {
      const testLine = line + w + " ";
      const metrics = ctx.measureText(testLine);
      if (metrics.width > maxWidth && line !== "") {
        lines.push(line.trim());
        line = w + " ";
      } else {
        line = testLine;
      }
    }
    lines.push(line.trim());

    // Center the quote block vertically in remaining space
    for (const l of lines) {
      ctx.fillText(l, size / 2, currentY);
      currentY += 42;
    }

    // 8. Story context & Footer
    if (data.storyTitle) {
      currentY += 20;
      ctx.fillStyle = textSecondary;
      ctx.font = "italic 20px 'Charter', Georgia, serif";
      ctx.fillText(`— From: ${data.storyTitle}`, size / 2, currentY);
    }

    // Bottom Watermark
    ctx.fillStyle = accent;
    ctx.font = "600 18px 'Inter', sans-serif";
    ctx.letterSpacing = "2px";
    ctx.fillText("ENLIGHTEND.APP", size / 2, size - 85);
  }, [isOpen, theme, data]);

  if (!isOpen) return null;

  const handleDownload = () => {
    const canvas = canvasRef.current;
    if (!canvas) return;
    const link = document.createElement("a");
    link.download = `enlightend-${data.title.toLowerCase().replace(/[^a-z0-9]+/g, "-")}.png`;
    link.href = canvas.toDataURL("image/png");
    link.click();
  };

  const handleShareOrCopy = async () => {
    const canvas = canvasRef.current;
    if (!canvas) return;

    canvas.toBlob(async (blob) => {
      if (!blob) return;
      const file = new File([blob], "contemplation.png", { type: "image/png" });

      if (navigator.canShare && navigator.canShare({ files: [file] })) {
        try {
          await navigator.share({
            title: data.title,
            text: `"${data.quote}" — via enlightend`,
            files: [file],
          });
          setCopyStatus("Shared!");
          setTimeout(() => setCopyStatus(null), 2500);
          return;
        } catch {
          // User cancelled
        }
      }

      // Fallback: Copy image to clipboard if ClipboardItem supported
      if (typeof ClipboardItem !== "undefined" && navigator.clipboard && navigator.clipboard.write) {
        try {
          await navigator.clipboard.write([
            new ClipboardItem({ "image/png": blob }),
          ]);
          setCopyStatus("Copied image to clipboard!");
          setTimeout(() => setCopyStatus(null), 2500);
          return;
        } catch {
          // Fallback to text copy
        }
      }

      // Final fallback: copy text
      navigator.clipboard.writeText(`"${data.quote}" — ${data.title} (enlightend)`);
      setCopyStatus("Copied quote to clipboard!");
      setTimeout(() => setCopyStatus(null), 2500);
    });
  };

  return (
    <div className="share-modal-overlay enter" onClick={onClose} role="dialog" aria-modal="true">
      <div className="share-modal-content" onClick={(e) => e.stopPropagation()}>
        <div className="share-modal-header">
          <div>
            <h3 className="share-modal-title">Share Dharmic Contemplation</h3>
            <p className="share-modal-sub">Generate a sacred verse card to save or share</p>
          </div>
          <button type="button" className="share-modal-close" onClick={onClose} aria-label="Close">
            ✕
          </button>
        </div>

        {/* Style Switcher */}
        <div className="share-modal-themes">
          <button
            type="button"
            className={`share-theme-btn ${theme === "parchment" ? "share-theme-btn--active" : ""}`}
            onClick={() => setTheme("parchment")}
          >
            Temple Parchment
          </button>
          <button
            type="button"
            className={`share-theme-btn ${theme === "sanctuary" ? "share-theme-btn--active" : ""}`}
            onClick={() => setTheme("sanctuary")}
          >
            Sanctuary Night
          </button>
        </div>

        {/* Canvas Preview */}
        <div className="share-modal-preview">
          <canvas
            ref={canvasRef}
            className="share-modal-canvas"
            style={{ maxWidth: "100%", height: "auto", borderRadius: "10px" }}
          />
        </div>

        {/* Action Buttons */}
        <div className="share-modal-actions">
          <button type="button" className="button-secondary" onClick={handleShareOrCopy}>
            {copyStatus || "Share / Copy Card"}
          </button>
          <button type="button" className="button-primary" onClick={handleDownload}>
            Download Image (PNG)
          </button>
        </div>
      </div>
    </div>
  );
}
