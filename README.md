# Powerglide marketing site

Static marketing site for Powerglide, a free MIT-licensed voice and command agent for Omarchy Linux. Copy, layout, and visual style follow the approved 21 December 2026 Omarchy-only mockup.

## Structure

```
index.html                 Single-page site (inline CSS, SVG marks, and a small script)
install.sh                 Arch / Omarchy installer served at the site root
assets/hero-paraglider.jpg Hero photograph
assets/ux/                 Omarchy interface screenshots used by the showcase
assets/logo/               Paramotor mark, favicon PNGs, and touch/social icons
scripts/check.sh           Local verification of files, links, and content rules
```

The page is plain HTML. There is no framework, bundler, or server-side code.

## Serve locally

From the repository root:

```bash
python3 -m http.server 8080
```

Then open [http://127.0.0.1:8080/](http://127.0.0.1:8080/).

You can also open `index.html` directly in a browser. A local HTTP server is closer to how the files will be hosted.

## Fonts

The mockup names Inter and JetBrains Mono, with system UI fallbacks. It does not load external fonts or CDNs. This site keeps that same font stack and does not add a font CDN.

## Checks

```bash
./scripts/check.sh
```

The script confirms that site files and referenced assets exist, internal links resolve, `install.sh` parses, GitHub links point at `https://github.com/powerglide-app/omarchy-powerglide`, and the page stays Omarchy-only with the required hygiene rules.

Source for the Omarchy app lives at [https://github.com/powerglide-app/omarchy-powerglide](https://github.com/powerglide-app/omarchy-powerglide).
