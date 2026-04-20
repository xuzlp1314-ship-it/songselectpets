#!/usr/bin/env bash
# build-blog.sh — 将 blog/*.md 转换为 HTML 页面 + 生成 index.json
# 依赖: npm install -g marked
# 用法: bash build-blog.sh

set -e
cd "$(dirname "$0")"

BLOG_DIR="blog"
INDEX_JSON="$BLOG_DIR/index.json"

if ! ls "$BLOG_DIR"/*.md 1>/dev/null 2>&1; then
  echo "[]" > "$INDEX_JSON"
  echo "No blog posts found."
  exit 0
fi

node -e "
const fs = require('fs');
const path = require('path');
const { marked } = require('marked');

const blogDir = 'blog';
const files = fs.readdirSync(blogDir).filter(f => f.endsWith('.md'));
const posts = [];

for (const file of files) {
  const raw = fs.readFileSync(path.join(blogDir, file), 'utf8');
  const slug = file.replace(/\.md$/, '');

  // Parse front matter
  const fmMatch = raw.match(/^---\n([\s\S]*?)\n---\n([\s\S]*)$/);
  let meta = {}, body = raw;
  if (fmMatch) {
    body = fmMatch[2];
    const fm = fmMatch[1];
    for (const line of fm.split('\n')) {
      const m = line.match(/^(\w+):\s*[\"']?(.*?)[\"']?\s*$/);
      if (m) meta[m[1]] = m[2];
    }
    // Parse tags list
    const tagLines = fm.match(/tags:\n((?: *- .*\n?)*)/);
    if (tagLines) {
      meta.tags = tagLines[1].split('\n').filter(l => l.trim().startsWith('-')).map(l => l.replace(/^ *- */, '').trim());
    }
  }

  const title = meta.title || slug;
  const date = meta.date || new Date().toISOString().slice(0, 10);
  const description = meta.description || '';
  const image = meta.image || '';
  const tags = meta.tags || [];

  // Convert markdown to HTML
  const htmlBody = marked.parse(body);

  // Generate HTML page
  const html = \`<!DOCTYPE html>
<html lang=\"en\">
<head>
  <meta charset=\"UTF-8\">
  <meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">
  <title>\${title} — SONGSELECT PETS Blog</title>
  <meta name=\"description\" content=\"\${description}\">
  <link rel=\"preconnect\" href=\"https://fonts.googleapis.com\">
  <link href=\"https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Playfair+Display:wght@600;700&display=swap\" rel=\"stylesheet\">
  <link rel=\"stylesheet\" href=\"../styles.css\">
  <style>
    .post-content { max-width: 760px; margin: 0 auto; padding: 60px 24px 80px; }
    .post-content h1 { font-family: 'Playfair Display', serif; font-size: 2.4rem; margin-bottom: 12px; color: var(--dark); }
    .post-content .post-meta { font-size: .9rem; color: var(--text-light); margin-bottom: 32px; }
    .post-content .post-body { font-size: 1.05rem; line-height: 1.8; color: var(--text); }
    .post-body h2 { font-family: 'Playfair Display', serif; font-size: 1.6rem; margin: 40px 0 16px; color: var(--dark); }
    .post-body h3 { font-size: 1.2rem; margin: 32px 0 12px; color: var(--dark); }
    .post-body p { margin-bottom: 16px; }
    .post-body ul, .post-body ol { margin: 16px 0; padding-left: 24px; }
    .post-body li { margin-bottom: 8px; }
    .post-body img { max-width: 100%; border-radius: var(--radius); margin: 24px 0; }
    .post-body blockquote { border-left: 3px solid var(--brand); padding: 12px 20px; margin: 24px 0; background: var(--brand-light); border-radius: 0 var(--radius) var(--radius) 0; }
    .post-body a { color: var(--brand); font-weight: 500; }
    .post-back { display: inline-flex; align-items: center; gap: 6px; color: var(--brand); font-weight: 600; margin-bottom: 32px; font-size: .9rem; transition: gap .2s; }
    .post-back:hover { gap: 10px; }
  </style>
</head>
<body>

<nav class=\"nav\" id=\"nav\">
  <div class=\"nav-inner\">
    <a href=\"../index.html\" class=\"logo\"><span class=\"logo-paw\">🐾</span> SONGSELECT <span>PETS</span></a>
    <div class=\"nav-links\">
      <a href=\"../index.html#products\" class=\"nav-dropdown\">Products
        <div class=\"dropdown-menu\">
          <a href=\"../products/snuffle-mat.html\">🧶 Snuffle Mat</a>
          <a href=\"../products/slow-feeder-bowl.html\">🥣 Slow Feeder Bowl</a>
          <a href=\"../products/lick-mat.html\">👅 Lick Mat</a>
          <a href=\"../products/pet-toy-set.html\">🧸 Pet Toy Set</a>
          <a href=\"../products/grooming-kit.html\">✂️ Grooming Kit</a>
          <a href=\"../products/leash-harness-set.html\">🦮 Leash & Harness Set</a>
        </div>
      </a>
      <a href=\"../blog.html\">Blog</a>
      <a href=\"../index.html#why-us\">Why Us</a>
      <a href=\"../about.html\">About Us</a>
      <a href=\"../index.html#quote\" class=\"btn-quote\">Get Free Quote</a>
    </div>
    <button class=\"hamburger\" id=\"hamburger\" aria-label=\"Menu\"><span></span><span></span><span></span></button>
  </div>
</nav>

<section class=\"page-hero\">
  <div class=\"container\">
    <div class=\"breadcrumb\"><a href=\"../index.html\">Home</a> / <a href=\"../blog.html\">Blog</a> / \${title}</div>
    <h1>\${title}</h1>
  </div>
</section>

<article class=\"post-content\">
  <a href=\"../blog.html\" class=\"post-back\">← Back to Blog</a>
  <div class=\"post-meta\">\${date}</div>
  <div class=\"post-body\">
    \${htmlBody}
  </div>
</article>

<footer class=\"footer\">
  <div class=\"container\">
    <div class=\"footer-inner\">
      <div><h4>🐾 SONGSELECT PETS</h4><p>Premium pet supplies wholesale — factory direct.</p></div>
      <div><h4>Products</h4><div class=\"footer-links\"><a href=\"../products/snuffle-mat.html\">Snuffle Mat</a><a href=\"../products/slow-feeder-bowl.html\">Slow Feeder Bowl</a><a href=\"../products/lick-mat.html\">Lick Mat</a><a href=\"../products/pet-toy-set.html\">Pet Toy Set</a><a href=\"../products/grooming-kit.html\">Grooming Kit</a><a href=\"../products/leash-harness-set.html\">Leash & Harness</a></div></div>
      <div><h4>Company</h4><div class=\"footer-links\"><a href=\"../about.html\">About Us</a><a href=\"../blog.html\">Blog</a><a href=\"../index.html#quote\">Get Quote</a></div></div>
      <div><h4>Support</h4><div class=\"footer-links\"><a href=\"#\">FAQ</a><a href=\"#\">Shipping Info</a></div></div>
    </div>
    <div class=\"footer-bottom\">© 2026 SONGSELECT PETS. All rights reserved.</div>
  </div>
</footer>

<script>
  const nav=document.getElementById('nav'),hamburger=document.getElementById('hamburger'),navLinks=document.querySelector('.nav-links');
  window.addEventListener('scroll',()=>{nav.classList.toggle('scrolled',window.scrollY>20)});
  hamburger.addEventListener('click',()=>{navLinks.classList.toggle('open')});
</script>

</body>
</html>\`;

  fs.writeFileSync(path.join(blogDir, slug + '.html'), html);
  posts.push({ slug, title, date, description, image, tags });
  console.log('Built:', slug + '.html');
}

// Sort by date desc, write index
posts.sort((a, b) => b.date.localeCompare(a.date));
fs.writeFileSync(path.join(blogDir, 'index.json'), JSON.stringify(posts, null, 2));
console.log('Index written. Total:', posts.length, 'posts.');
"
