import Verso.Doc.Html
import VersoBlog
import LeaderboardSite.Copy

open Verso.Genre Blog Theme Template
open Verso.Genre.Blog.Site.Syntax
open Verso.Output Html
open LeaderboardSite.Copy

private def textHtml (s : String) : Html := Html.text true s

/--
Copied from VersoManual.Html. `addSlashJs` should likely be added to the
`Verso.Genre.Blog.Template.builtinHeader`, which would allow this to be
removed.

If the current address has no trailing slash, then add it. Otherwise, relative URLs don't work right
on servers that don't do this step.

This is a hack - it only helps clients with JS enabled, and should really be fixed in the server
configuration. But not all hosts allow this to happen, and most clients have JS enabled.
-/
def addSlashJs : String :=
r#"(function(){
  const {protocol:proto, host:hostName, pathname:path, search:srch, hash:hsh} = window.location;
  if (!(path.endsWith("/") || path.endsWith(".html"))) {
    window.location.replace(`${proto}//${hostName}${path}/${srch}${hsh}`);
  }
})()"#

def theme (_name : String) (siteName : String) : Theme := {
  Theme.default with
  primaryTemplate := do
    let title ← param (α := String) "title"
    let path := (← read).path
    let isHome := path.isEmpty
    let isPreview := path[0]? == some "preview"
    let isLegacyFront := path.size == 1 && path[0]? == some "legacy"
    let isLifecycleAware := isHome || isPreview ||
      path[0]? == some "problems" ||
      path[0]? == some "formalization-evaluation" ||
      path[0]? == some "software-verification" ||
      path[0]? == some "open-problems" ||
      path[0]? == some "open-conjectures" ||
      path[0]? == some "recent"
    let isWide := isLifecycleAware || isLegacyFront
    let pageClass :=
      if isPreview then "home-page preview-page"
      else if isLifecycleAware then "home-page lifecycle-page"
      else if isLegacyFront then "home-page legacy-page"
      else "inner-page"
    -- Verso emits a `<base href>` tag pointing at the site root, so all
    -- relative URLs in the page resolve against that base. Asset and nav
    -- hrefs below use plain relative paths (no leading `/` or `../`).
    -- Wide pages emit their own wrappers, so the theme renders their content
    -- directly. Inner pages get the standard prose
    -- container from the theme.
    let pageCopy ←
      if isWide then
        pure (← param "content")
      else
        pure {{
          <div class="wrap prose page-copy">
            {{ ← param "content" }}
          </div>
        }}
    let githubIcon : Html := {{
      <svg viewBox="0 0 16 16" fill="currentColor" aria-hidden="true">
        <path d="M8 0C3.58 0 0 3.58 0 8c0 3.54 2.29 6.53 5.47 7.59.4.07.55-.17.55-.38 0-.19-.01-.82-.01-1.49-2.01.37-2.53-.49-2.69-.94-.09-.23-.48-.94-.82-1.13-.28-.15-.68-.52-.01-.53.63-.01 1.08.58 1.23.82.72 1.21 1.87.87 2.33.66.07-.52.28-.87.51-1.07-1.78-.2-3.64-.89-3.64-3.95 0-.87.31-1.59.82-2.15-.08-.2-.36-1.02.08-2.12 0 0 .67-.21 2.2.82.64-.18 1.32-.27 2-.27.68 0 1.36.09 2 .27 1.53-1.04 2.2-.82 2.2-.82.44 1.1.16 1.92.08 2.12.51.56.82 1.27.82 2.15 0 3.07-1.87 3.75-3.65 3.95.29.25.54.73.54 1.48 0 1.07-.01 1.93-.01 2.2 0 .21.15.46.55.38A8.013 8.013 0 0016 8c0-4.42-3.58-8-8-8z"/>
      </svg>
    }}
    return {{
      <html lang="en">
        <head>
          <script>
            {{addSlashJs}}
          </script>
          <meta charset="UTF-8"/>
          <meta name="viewport" content="width=device-width, initial-scale=1"/>
          <title>{{ title }}{{textHtml pageTitleSeparator}}{{textHtml siteName}}</title>
          <link rel="preconnect" href="https://fonts.googleapis.com"/>
          <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin="anonymous"/>
          <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Open+Sans:wght@300;400;500;600;700&family=Fira+Code:wght@400;500&display=swap"/>
          {{← builtinHeader }}
          <link rel="icon" type="image/svg+xml" href="static/favicon.svg"/>
          <link rel="stylesheet" href="static/style.css"/>
          <script src="static/theme-toggle.js"></script>
          <script defer="true" src="static/background.js"></script>
          <script defer="true" src="static/site.js"></script>
          <script defer="true" src="static/lifecycle-preview.js"></script>
        </head>
        <body class={{pageClass}}>
          <div class="site-shell">
            <header class="topbar">
              <div class="wrap topbar-inner">
                <a class="wordmark" href=".">
                  <span class="wordmark-mark">{{textHtml wordmarkMark}}</span>
                  <span class="wordmark-text">{{textHtml wordmarkText}}</span>
                </a>
                <div class="topbar-actions">
                  <nav class="top">
                    <ol>
                      <li><a href="problems/">{{textHtml navProblems}}</a></li>
                      <li><a href="submit/">{{textHtml navSubmit}}</a></li>
                    </ol>
                  </nav>
                  <a class="topbar-github" href="https://github.com/leanprover/lean-eval-leaderboard"
                     aria-label={{topbarGithubAria}}
                     target="_blank" rel="noopener">{{githubIcon}}</a>
                  <button class="theme-toggle" type="button" aria-label={{themeToggleAria}}>
                    <span class="icon-sun" aria-hidden="true">{{textHtml themeToggleSunGlyph}}</span>
                    <span class="icon-moon" aria-hidden="true">{{textHtml themeToggleMoonGlyph}}</span>
                  </button>
                </div>
              </div>
            </header>
            <main class="page" role="main">
              {{pageCopy}}
            </main>
            <footer class="footer">
              <div class="wrap footer-inner">
                <div class="footer-row footer-row--repos">
                  <span>{{textHtml footerTagline}}</span>
                  <a href="https://github.com/leanprover/lean-eval">{{githubIcon}}<span>{{textHtml footerBenchmarkRepo}}</span></a>
                  <a href="https://github.com/leanprover/lean-eval-leaderboard">{{githubIcon}}<span>{{textHtml footerResultsRepo}}</span></a>
                </div>
                <div class="footer-row footer-row--community">
                  <span>{{textHtml footerCommunityHeading}}</span>
                  <a href="https://lean-lang.org/">{{textHtml footerLinkLean}}</a>
                  <a href="https://mathlib-initiative.org/">{{textHtml footerLinkMathlibInitiative}}</a>
                  <a href="https://leanprover.zulipchat.com/">{{textHtml footerLinkZulip}}</a>
                </div>
                <div class="footer-row footer-row--acknowledgement">
                  <span>{{textHtml footerAcknowledgement}}</span>
                </div>
              </div>
            </footer>
          </div>
        </body>
      </html>
    }}
}
