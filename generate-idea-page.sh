#!/bin/bash
# generate-idea-page.sh — One-shot landing page generator for Lab do Pedroni ideas
# Usage: ./generate-idea-page.sh "slug" "Título da Ideia" "Descrição curta" "URL do protótipo" ["screenshot.png"]
#
# Example:
#   ./generate-idea-page.sh "workout-ai" "Treino AI" "Seu personal trainer que aprende com você" "https://rpedroni.github.io/project-workout-ai/" "screenshot.png"
#
# This creates ideas/<slug>/index.html with email capture form + link to prototype
# Then commit + push to deploy automatically via GitHub Pages

set -e

SLUG="$1"
TITLE="$2"
DESC="$3"
PROTO_URL="$4"
SCREENSHOT="${5:-}"

if [ -z "$SLUG" ] || [ -z "$TITLE" ] || [ -z "$DESC" ]; then
  echo "Usage: $0 <slug> <title> <description> [prototype-url] [screenshot-path]"
  echo ""
  echo "Example:"
  echo "  $0 workout-ai 'Treino AI' 'Seu personal trainer que aprende com você' 'https://rpedroni.github.io/project-workout-ai/'"
  exit 1
fi

DIR="ideas/$SLUG"
mkdir -p "$DIR"

# Generate screenshot tag
if [ -n "$SCREENSHOT" ] && [ -f "$SCREENSHOT" ]; then
  cp "$SCREENSHOT" "$DIR/screenshot.png"
  SCREENSHOT_HTML='<img src="screenshot.png" alt="Preview" class="screenshot">'
else
  SCREENSHOT_HTML='<div class="screenshot-placeholder">🚀 Preview em breve</div>'
fi

# Generate prototype button
if [ -n "$PROTO_URL" ]; then
  PROTO_HTML="<a href=\"$PROTO_URL\" target=\"_blank\" class=\"btn btn-proto\">🔗 Testar o Protótipo</a>"
else
  PROTO_HTML=""
fi

cat > "$DIR/index.html" << 'HEREDOC_START'
<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <meta name="robots" content="noindex, nofollow">
HEREDOC_START

cat >> "$DIR/index.html" << HEREDOC_TITLE
  <title>🐒 Lab do Pedroni — $TITLE</title>
HEREDOC_TITLE

cat >> "$DIR/index.html" << 'HEREDOC_STYLE'
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link href="https://fonts.googleapis.com/css2?family=DM+Sans:ital,opsz,wght@0,9..40,100..1000;1,9..40,100..1000&family=JetBrains+Mono:wght@400;600&display=swap" rel="stylesheet">
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    :root {
      --bg: #111111;
      --card: #1a1a1a;
      --accent: #06d6a0;
      --accent-dim: rgba(6, 214, 160, 0.1);
      --accent-border: rgba(6, 214, 160, 0.2);
      --text: #ffffff;
      --text-dim: #888888;
    }
    html { scroll-behavior: smooth; }
    body {
      font-family: 'DM Sans', -apple-system, sans-serif;
      background: var(--bg);
      color: var(--text);
      line-height: 1.6;
      min-height: 100vh;
      overflow-x: hidden;
    }
    body::before {
      content: '';
      position: fixed;
      top: 0; left: 0; right: 0; bottom: 0;
      background-image:
        linear-gradient(rgba(6, 214, 160, 0.02) 1px, transparent 1px),
        linear-gradient(90deg, rgba(6, 214, 160, 0.02) 1px, transparent 1px);
      background-size: 40px 40px;
      pointer-events: none;
      z-index: 0;
    }
    .glow-tl {
      position: fixed; top: -300px; left: -300px;
      width: 800px; height: 800px;
      background: radial-gradient(circle, rgba(6, 214, 160, 0.06) 0%, transparent 60%);
      pointer-events: none; z-index: 0;
    }
    .container {
      max-width: 580px;
      margin: 0 auto;
      padding: 60px 24px;
      position: relative;
      z-index: 1;
      text-align: center;
    }
    .badge {
      display: inline-flex;
      align-items: center;
      gap: 6px;
      padding: 6px 14px;
      background: var(--accent-dim);
      border: 1px solid var(--accent-border);
      border-radius: 100px;
      font-size: 0.85rem;
      color: var(--accent);
      font-weight: 600;
      margin-bottom: 24px;
    }
    h1 {
      font-size: clamp(2rem, 6vw, 2.8rem);
      font-weight: 800;
      line-height: 1.2;
      margin-bottom: 16px;
    }
    h1 .accent { color: var(--accent); }
    .desc {
      font-size: 1.15rem;
      color: var(--text-dim);
      margin-bottom: 40px;
      max-width: 480px;
      margin-left: auto;
      margin-right: auto;
    }
    .screenshot {
      width: 100%;
      border-radius: 12px;
      border: 1px solid rgba(255,255,255,0.1);
      margin-bottom: 32px;
      box-shadow: 0 20px 60px rgba(0,0,0,0.5);
    }
    .screenshot-placeholder {
      width: 100%;
      padding: 80px 20px;
      border-radius: 12px;
      border: 2px dashed rgba(6, 214, 160, 0.3);
      background: var(--card);
      margin-bottom: 32px;
      font-size: 1.5rem;
      color: var(--text-dim);
    }
    .btn {
      display: inline-block;
      padding: 14px 32px;
      border-radius: 8px;
      font-size: 1rem;
      font-weight: 700;
      text-decoration: none;
      transition: all 0.2s;
      cursor: pointer;
      border: none;
    }
    .btn-proto {
      background: var(--accent);
      color: #111;
      margin-bottom: 24px;
    }
    .btn-proto:hover {
      transform: translateY(-2px);
      box-shadow: 0 4px 20px rgba(6, 214, 160, 0.3);
    }
    .divider {
      width: 60px;
      height: 2px;
      background: var(--accent-border);
      margin: 40px auto;
    }
    .cta-section h2 {
      font-size: 1.4rem;
      margin-bottom: 8px;
    }
    .cta-section .sub {
      color: var(--text-dim);
      font-size: 0.95rem;
      margin-bottom: 24px;
    }
    .email-form {
      display: flex;
      gap: 8px;
      max-width: 420px;
      margin: 0 auto;
    }
    .email-form input {
      flex: 1;
      padding: 12px 16px;
      border-radius: 8px;
      border: 1px solid rgba(255,255,255,0.15);
      background: var(--card);
      color: var(--text);
      font-size: 1rem;
      font-family: inherit;
      outline: none;
      transition: border-color 0.2s;
    }
    .email-form input:focus {
      border-color: var(--accent);
    }
    .email-form button {
      padding: 12px 20px;
      border-radius: 8px;
      background: var(--accent);
      color: #111;
      font-weight: 700;
      font-size: 0.95rem;
      cursor: pointer;
      border: none;
      white-space: nowrap;
      transition: all 0.2s;
    }
    .email-form button:hover {
      transform: translateY(-1px);
      box-shadow: 0 4px 12px rgba(6, 214, 160, 0.3);
    }
    .success-msg {
      display: none;
      padding: 16px;
      background: var(--accent-dim);
      border: 1px solid var(--accent-border);
      border-radius: 8px;
      color: var(--accent);
      font-weight: 600;
      margin-top: 16px;
      max-width: 420px;
      margin-left: auto;
      margin-right: auto;
    }
    .footer {
      margin-top: 60px;
      color: var(--text-dim);
      font-size: 0.85rem;
    }
    .footer a {
      color: var(--accent);
      text-decoration: none;
    }
    .counter {
      display: inline-flex;
      align-items: center;
      gap: 4px;
      padding: 4px 10px;
      background: var(--card);
      border-radius: 100px;
      font-size: 0.8rem;
      color: var(--text-dim);
      margin-top: 12px;
    }
    @media (max-width: 480px) {
      .email-form {
        flex-direction: column;
      }
      .email-form button {
        width: 100%;
      }
    }
  </style>
</head>
<body>
  <div class="glow-tl"></div>
  <div class="container">
    <div class="badge">🐒 Lab do Pedroni</div>
HEREDOC_STYLE

cat >> "$DIR/index.html" << HEREDOC_CONTENT
    <h1><span class="accent">$TITLE</span></h1>
    <p class="desc">$DESC</p>

    $SCREENSHOT_HTML

    $PROTO_HTML
HEREDOC_CONTENT

# Generate a unique form ID from slug
FORM_ID="lab-${SLUG}"

cat >> "$DIR/index.html" << HEREDOC_CTA
    <div class="divider"></div>

    <div class="cta-section">
      <h2>Quer ser avisado quando lançar?</h2>
      <p class="sub">Zero spam. Só um aviso quando sair.</p>

      <form class="email-form" id="signup-form">
        <input type="email" id="email-input" placeholder="seu@email.com" required>
        <button type="submit">Avisa-me 🔔</button>
      </form>

      <div class="success-msg" id="success-msg">
        ✅ Anotado! Você vai ser o primeiro a saber.
      </div>

      <div class="counter" id="counter" style="display:none">
        <span>👥</span> <span id="count">0</span> pessoas interessadas
      </div>
    </div>

    <div class="footer">
      <p><a href="https://rpedroni.github.io/project-lab-landing/">← Voltar pro Lab</a></p>
      <p style="margin-top: 8px">Feito com ☕ por <a href="https://instagram.com/rpedroni" target="_blank">@rpedroni</a></p>
    </div>
  </div>

  <script>
    // Simple email collection via localStorage + optional webhook
    const IDEA_KEY = '$FORM_ID';

    // Load existing signups
    const stored = JSON.parse(localStorage.getItem('lab-signups') || '{}');
    const signups = stored[IDEA_KEY] || [];

    // Show counter if signups exist
    if (signups.length > 0) {
      document.getElementById('counter').style.display = 'inline-flex';
      document.getElementById('count').textContent = signups.length;
    }

    document.getElementById('signup-form').addEventListener('submit', async (e) => {
      e.preventDefault();
      const email = document.getElementById('email-input').value.trim();
      if (!email) return;

      // Store locally
      if (!signups.includes(email)) {
        signups.push(email);
        const all = JSON.parse(localStorage.getItem('lab-signups') || '{}');
        all[IDEA_KEY] = signups;
        localStorage.setItem('lab-signups', JSON.stringify(all));
      }

      // Show success
      document.getElementById('signup-form').style.display = 'none';
      document.getElementById('success-msg').style.display = 'block';
      document.getElementById('counter').style.display = 'inline-flex';
      document.getElementById('count').textContent = signups.length;

      // Optional: send to webhook (uncomment and set URL)
      // try {
      //   await fetch('YOUR_WEBHOOK_URL', {
      //     method: 'POST',
      //     headers: { 'Content-Type': 'application/json' },
      //     body: JSON.stringify({ idea: IDEA_KEY, email, timestamp: new Date().toISOString() })
      //   });
      // } catch(e) { /* silent fail — local storage is the backup */ }
    });
  </script>
</body>
</html>
HEREDOC_CTA

echo ""
echo "✅ Created: $DIR/index.html"
echo "📎 URL (after push): https://rpedroni.github.io/project-lab-landing/ideas/$SLUG/"
echo ""
echo "Deploy:"
echo "  cd /tmp/project-lab-landing"
echo "  git add . && git commit -m 'Add idea: $TITLE' && git push"
