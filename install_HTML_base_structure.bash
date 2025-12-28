#!/bin/bash

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function for colored output
print_status() {
    if [ "$1" = "success" ]; then
        echo -e "${GREEN}✓ $2${NC}"
        echo
    elif [ "$1" = "error" ]; then
        echo -e "${RED}✗ $2${NC}"
        echo
    elif [ "$1" = "info" ]; then
        echo -e "${YELLOW}ℹ $2${NC}"
        echo
    fi
}

# Check repo exist or create
if [ ! -d './.git' ]; then
  print_status "info" "Initializing Git repository..."
  git init >/dev/null

  if [ $? -eq 0 ]; then
    print_status "success" "Git repository initialized successfully."
  else
  print_status "error" "Failed to initialize Git repository."
  fi
else
  print_status "info" "Git repository already exists."
fi

# Create folders
print_status "info" "Creating directories..."
mkdir styles assets 2>/dev/null


# Get and set normalize.css
print_status "info" "Downloading normalize.css..."
curl -s -f https://necolas.github.io/normalize.css/latest/normalize.css -o styles/normalize.css

if [ $? -eq 0 ]; then
    print_status "success" "normalize.css downloaded"
else
    print_status "error" "Failed to download normalize.css"
fi

# Optional: Create font file
if [ ! -f './styles/fonts.css' ]; then
    read -p "Create fonts.css? (y/n): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        cat > ./styles/fonts.css << 'EOF'
/* Fonts */
@font-face {
  font-family: '';
  font-weight: ;
  src: ;
}
EOF
        print_status "success" "fonts.css created"
    fi
fi

# Create main.css
print_status "info" "Creating main.css..."

cat > ./styles/main.css << EOF
/* Main CSS */
$(if [ -f './styles/normalize.css' ]; then echo '@import url("./styles/normalize.css");'; fi)
$(if [ -f './styles/fonts.css' ]; then echo '@import url("./styles/fonts.css");'; fi)

/* Reset and base styles */
* {
  margin: 0;
  padding: 0;
  box-sizing: border-box;
}
EOF

print_status "success" "main.css created"

# Create index.html and add basic html
print_status "info" "Creating index.html..."

cat  > ./index.html << EOF
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  $(if [ -f './styles/main.css' ]; then echo '<link rel="stylesheet" href="./styles/main.css">'; fi)
  <title>Document</title>
</head>
<body>
</body>
</html>
EOF

print_status "success" "index.html created"

# Verification
print_status "info" "Verifying setup..."

echo "Project structure:"
echo
tree -L 2 2>/dev/null || ls -la
echo


echo "File status:"
echo
[ -d "./styles" ] && print_status "success" "styles directory exists" || print_status "error" "styles directory missing"
[ -d "./assets" ] && print_status "success" "assets directory exists" || print_status "error" "assets directory missing"
[ -d "./.git" ] && print_status "success" "Git repository exists" || print_status "error" "Git repository missing"
[ -f './styles/normalize.css' ] && print_status "success" "normalize.css exists" || print_status "error" "normalize.css missing"
[ -f './styles/main.css' ] && print_status "success" "main.css exists" || print_status "error" "main.css missing"
[ -f './index.html' ] && print_status "success" "index.html exists" || print_status "error" "index.html missing"


# Optional: Delete install script
read -p "Delete install script? (y/n): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
  rm install.bash 2>/dev/null
  print_status "success" "install script deleted"
fi


print_status "success" "...Done"
