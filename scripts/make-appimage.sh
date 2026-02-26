#!/usr/bin/env bash
# AppImage generator. By José Puga 2026. GPL3
set -ueo pipefail

# Set to your real icon size
ICON_SIZE=256

[ "$#" -ne 2 ] && {
    echo "Usage: $0 executable_file \"Your Aplication Name\""
    echo "  executable_file: Only the file name, no path"
    echo "  Name: How your application will be see on desktop"
    echo
    echo "If you need to add special libraries, create a file extra-libs.txt"
    echo "and add a library name (no path) by line"
    echo
    exit 1
}

FILE_NAME="$1"
APP_NAME="$2"
EXTRA_LIBS_FILE="extra-libs.txt"


# Check the main tool
if ! command -v appimage-builder &>/dev/null; then
    echo "appimage-builder is required. You can install it with pip. Locally:"
    echo "    pip install --user appimage-builder"
    echo
    echo "Or using a venv."
    echo
    exit 1
fi

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
work_dir="$(pwd)"

echo "Working directory is $work_dir"
echo

# Check project files
error=false

# Executable
echo "Checking executable..."
file="$FILE_NAME"
[ ! -x "$file" ] && {
    echo "$file: Not executable found!."
    echo
    error=true
}

# Icon (a few extensions)
echo "Checking icon PNG file ${ICON_SIZE}x${ICON_SIZE}..."
[ ! -f "$file.png" ] && {
    echo "$file.png: Icon not found!."
    echo
    error=true
}

# Desktop
echo "Checking desktop file..."
[ ! -f "$file.desktop" ] && {
    echo "$file.desktop: Not found!."
    echo "Create a desktop file with a content similar to:"
    cat << EOF
   [Desktop Entry]
   Type=Application
   Name=Your Application Name
   Exec=$FILE_NAME
   Icon=$FILE_NAME
   Categories=YourCategory;YourOptionalCategory;
EOF
    echo
    error=true
    
}

# Version
version=
echo "Checking version file for lazarus (version.inc) or generic (VERSION)..."
if [ -f version.inc ]; then
    version=$(awk -F"'" '{print $2}' version.inc)
elif [ -f VERSION ]; then
    version=$(<VERSION)
fi

if [ -z "${version}" ]; then 
    echo "Version file not found of file is empty. Version file must be:"
    echo "   version.inc: Lazarus project. IE: APP_VERSION='1.0.1'"
    echo "   VERSION: Contains only the version. IE: 1.0.1"
    echo
    error=true
else
    echo "Found version: $version"
    echo
fi

[ "$error" = true ] && exit 1


echo "Creating AppDir/ skeleton..."
rm -fr "$work_dir/AppDir/"
rm -fr "$work_dir/appimage-build/"
mkdir -p AppDir/usr/bin
mkdir -p AppDir/usr/share/icons/hicolor/${ICON_SIZE}x${ICON_SIZE}/apps


echo "Copying files..."
cp "$FILE_NAME" AppDir/usr/bin
cp "$FILE_NAME.desktop" AppDir
cp "$FILE_NAME.png" AppDir/usr/share/icons/hicolor/${ICON_SIZE}x${ICON_SIZE}/apps

echo "Creating AppImageBuilder.yaml..."
cat > AppImageBuilder.yml <<EOF
version: 1

AppDir:
  path: ./AppDir
  app_info:
    id: $FILE_NAME
    name: $APP_NAME
    exec: usr/bin/$FILE_NAME
    exec_args: ""
    icon: $FILE_NAME
    version: "$version"

  apt:
    arch: amd64
    sources:
      - sourceline: "deb http://archive.ubuntu.com/ubuntu jammy main universe"
        key_url: "https://keyserver.ubuntu.com/pks/lookup?op=get&search=0x871920D1991BC93C"
    include:

AppImage:
  arch: x86_64
EOF


# Extra libs
[ -f "$EXTRA_LIBS_FILE" ] && {
    echo "Copying extra libraries..."    
    mkdir -p AppDir/usr/lib
    while IFS= read -r libname; do
        # ignore empty lines and comments
        [[ -z "$libname" || "$libname" =~ ^# ]] && continue

        # Get fullpath with ldconfig
        libpath=$(ldconfig -p | awk -v name="$libname" '
            $0 ~ name {
                print $NF
                exit
            }
        ')
                
        if [[ -n "$libpath" && -f "$libpath" ]]; then
            echo "  + $libpath"
            cp -L "$libpath" AppDir/usr/lib/ #Avoid symlinks
        else
            echo "  - $libpath : WARNING: not found."
        fi
    done < "$EXTRA_LIBS_FILE"     
    
}


echo "Bulding AppImage..."
appimage-builder --skip-test

echo "Renaming image to \"linuxdeploy style\"..."
UNDERLINE_NAME=$(echo "$APP_NAME" | tr ' ' '_')
mv "$APP_NAME-$version-x86_64.AppImage" "$UNDERLINE_NAME-x86_64.AppImage"
