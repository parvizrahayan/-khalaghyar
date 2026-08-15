#!/usr/bin/env bash
# خلاق‌یار — انتشار روی GitHub Pages
# اجرا در Git Bash:  bash publish.sh

set -euo pipefail

cd "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BOLD='\033[1m'
NC='\033[0m'

ok()   { echo -e "${GREEN}[OK]${NC} $*"; }
info() { echo -e "${CYAN}[>]${NC} $*"; }
warn() { echo -e "${YELLOW}[!]${NC} $*"; }
err()  { echo -e "${RED}[X]${NC} $*"; }

echo
echo -e "${BOLD}========================================${NC}"
echo -e "${BOLD}   خلاق‌یار  |  انتشار روی گیت‌هاب${NC}"
echo -e "${BOLD}========================================${NC}"
echo

# --- پیش‌نیازها ---
if ! command -v git >/dev/null 2>&1; then
  err "Git نصب نیست. از https://git-scm.com نصب کنید."
  exit 1
fi
ok "Git: $(git --version)"

for f in index.html styles.css app.js; do
  if [[ ! -f "$f" ]]; then
    err "فایل ضروری پیدا نشد: $f"
    err "همه فایل‌های پروژه باید کنار publish.sh باشند."
    exit 1
  fi
done
ok "فایل‌های داشبورد موجود است."

# --- فایل‌های کمکی در صورت نبود ---
if [[ ! -f .gitignore ]]; then
  cat > .gitignore << 'EOF'
.DS_Store
Thumbs.db
*.log
.idea/
.vscode/
*.tmp
node_modules/
*.bak
EOF
  ok ".gitignore ساخته شد."
fi

if [[ ! -f .gitattributes ]]; then
  cat > .gitattributes << 'EOF'
* text=auto eol=lf
*.sh text eol=lf
EOF
fi

if [[ ! -f .nojekyll ]]; then
  touch .nojekyll
  ok ".nojekyll ساخته شد (لازم برای GitHub Pages)."
fi

if [[ ! -f LICENSE ]]; then
  cat > LICENSE << 'EOF'
MIT License

Copyright (c) 2026 Khalaghyar contributors

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
EOF
fi

# --- Git init ---
if [[ ! -d .git ]]; then
  git init
  ok "مخزن Git ساخته شد."
else
  ok "مخزن Git از قبل وجود دارد."
fi

git branch -M main 2>/dev/null || true

# --- هویت Git (فقط محلی، برای این ریپو) ---
if ! git config user.name >/dev/null 2>&1; then
  echo
  read -r -p "نام شما برای Git (مثلاً Ali Rezaei): " GIT_NAME
  if [[ -z "${GIT_NAME}" ]]; then
    err "نام خالی است."
    exit 1
  fi
  git config user.name "${GIT_NAME}"
fi

if ! git config user.email >/dev/null 2>&1; then
  read -r -p "ایمیل شما برای Git (همان ایمیل گیت‌هاب): " GIT_EMAIL
  if [[ -z "${GIT_EMAIL}" ]]; then
    err "ایمیل خالی است."
    exit 1
  fi
  git config user.email "${GIT_EMAIL}"
fi
ok "Git identity: $(git config user.name) <$(git config user.email)>"

# --- Commit ---
git add -A
if git diff --cached --quiet; then
  warn "تغییر جدیدی برای commit نیست."
else
  COMMIT_MSG="انتشار داشبورد خلاق‌یار"
  git commit -m "${COMMIT_MSG}"
  ok "Commit انجام شد."
fi

# --- انتخاب روش انتشار ---
echo
echo "روش انتشار را انتخاب کنید:"
echo "  1) ساخت ریپوی جدید و انتشار خودکار با GitHub CLI  (پیشنهادی)"
echo "  2) پوش به ریپویی که از قبل ساخته‌اید (آدرس remote)"
echo "  3) فقط commit محلی — خودم بعداً پوش می‌کنم"
echo
read -r -p "گزینه [1/2/3]: " CHOICE
CHOICE=${CHOICE:-1}

has_gh=false
if command -v gh >/dev/null 2>&1; then
  has_gh=true
fi

enable_pages() {
  local owner repo
  owner="$(gh repo view --json owner --jq .owner.login)"
  repo="$(gh repo view --json name --jq .name)"
  info "فعال‌سازی GitHub Pages..."
  if gh api --method POST "repos/${owner}/${repo}/pages" \
      -f "source[branch]=main" -f "source[path]=/" >/dev/null 2>&1; then
    ok "GitHub Pages فعال شد."
  else
    warn "Pages شاید از قبل فعال باشد یا باید دستی روشن شود."
    warn "Settings → Pages → Deploy from a branch → main / root"
  fi

  local url
  if [[ "${repo}" == "${owner}.github.io" ]]; then
    url="https://${owner}.github.io/"
  else
    url="https://${owner}.github.io/${repo}/"
  fi
  echo
  echo -e "${GREEN}${BOLD}آدرس داشبورد (۱ تا ۲ دقیقه بعد باز می‌شود):${NC}"
  echo -e "${CYAN}${url}${NC}"
  echo
}

push_existing() {
  git push -u origin main
  ok "Push انجام شد."
  if $has_gh && gh auth status >/dev/null 2>&1; then
    enable_pages
  else
    echo
    warn "GitHub Pages را دستی فعال کنید:"
    echo "  Settings → Pages → Source: Deploy from a branch → main → / (root) → Save"
    if git remote get-url origin >/dev/null 2>&1; then
      remote="$(git remote get-url origin)"
      # تبدیل git@ و .git به لینک تنظیمات
      pages_hint="$(echo "${remote}" | sed -e 's#git@github.com:#https://github.com/#' -e 's#\.git$##')"
      echo "  ${pages_hint}/settings/pages"
    fi
  fi
}

case "${CHOICE}" in
  1)
    if ! $has_gh; then
      err "GitHub CLI (gh) نصب نیست."
      echo "  نصب: https://cli.github.com"
      echo "  بعد از نصب:  gh auth login"
      echo
      warn "فعلاً گزینه 2 یا 3 را بزنید، یا gh را نصب کنید و دوباره publish.sh را اجرا کنید."
      exit 1
    fi
    if ! gh auth status >/dev/null 2>&1; then
      info "ورود به گیت‌هاب..."
      gh auth login
    fi
    ok "GitHub CLI آماده است."

    DEFAULT_REPO="khalaghyar"
    echo
    read -r -p "نام ریپو [${DEFAULT_REPO}]: " REPO_NAME
    REPO_NAME=${REPO_NAME:-$DEFAULT_REPO}

    read -r -p "ریپو عمومی باشد؟ [Y/n]: " VIS
    VIS=${VIS:-Y}
    if [[ "${VIS}" =~ ^[Nn] ]]; then
      VISIBILITY="--private"
      warn "ریپوی خصوصی: GitHub Pages رایگان معمولاً برای ریپوی عمومی است."
    else
      VISIBILITY="--public"
    fi

    if git remote get-url origin >/dev/null 2>&1; then
      warn "ریموت origin از قبل هست: $(git remote get-url origin)"
      read -r -p "همین ریموت پوش شود؟ [Y/n]: " USE_EXISTING
      USE_EXISTING=${USE_EXISTING:-Y}
      if [[ "${USE_EXISTING}" =~ ^[Yy] ]]; then
        push_existing
        echo
        read -r -p "Enter بزنید برای خروج..."
        exit 0
      else
        git remote remove origin
      fi
    fi

    info "ساخت ریپو و پوش..."
    gh repo create "${REPO_NAME}" ${VISIBILITY} --source=. --remote=origin --push
    ok "ریپو ساخته و پوش شد."
    enable_pages
    echo -e "ریپو: ${CYAN}$(gh repo view --json url --jq .url)${NC}"
    ;;

  2)
    echo
    echo "اول در github.com یک ریپوی خالی بسازید (بدون README)."
    read -r -p "آدرس ریپو (مثلاً https://github.com/USER/khalaghyar.git): " REMOTE_URL
    if [[ -z "${REMOTE_URL}" ]]; then
      err "آدرس خالی است."
      exit 1
    fi
    if git remote get-url origin >/dev/null 2>&1; then
      git remote set-url origin "${REMOTE_URL}"
    else
      git remote add origin "${REMOTE_URL}"
    fi
    info "در حال push... اگر رمز خواست، Personal Access Token بزنید (نه پسورد)."
    warn "گیت‌هاب پسورد حساب را قبول نمی‌کند. Token: https://github.com/settings/tokens"
    push_existing
    ;;

  3)
    ok "فقط commit محلی انجام شد."
    echo "بعداً:"
    echo "  git remote add origin https://github.com/USER/REPO.git"
    echo "  git push -u origin main"
    ;;

  *)
    err "گزینه نامعتبر."
    exit 1
    ;;
esac

echo
ok "تمام."
echo
read -r -p "Enter بزنید برای خروج..."