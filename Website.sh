
#!/data/data/com.termux/files/usr/bin/bash

# HTML CSS JS Auto GitHub Upload System

PROJECT="$HOME/sigma-web-development"

# Check project directory
if [ ! -d "$PROJECT/.git" ]; then
    echo "Error: GitHub project not found!"
    exit 1
fi

echo "================================"
echo "  GITHUB AUTO UPLOAD STARTED"
echo "================================"
echo "Watching: $PROJECT"

cd "$PROJECT" || exit 1

# Watch project for changes
inotifywait -m -r \
-e close_write,moved_to,create,delete \
--exclude '(^|/)\.git(/|$)|(^|/)(node_modules|\.next|dist|build)(/|$)' \
. |
while read -r directory event filename; do

    sleep 2

    # Check for changes
    if ! git diff --quiet || ! git diff --cached --quiet || \
       [ -n "$(git ls-files --others --exclude-standard)" ] || \
       [ -n "$(git ls-files --deleted)" ]; then

        echo ""
        echo "Change detected: $directory$filename"

        git add -A

        if git commit -m "Auto update: $(date '+%Y-%m-%d %H:%M:%S')"; then

            echo "Uploading to GitHub..."

            if git push origin HEAD; then
                echo "SUCCESS: GitHub updated!"
            else
                echo "ERROR: Upload failed. Check connection."
            fi

        fi
    fi

done
