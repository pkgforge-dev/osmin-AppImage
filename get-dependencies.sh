#!/bin/sh

set -eu

ARCH=$(uname -m)

echo "Installing package dependencies..."
echo "---------------------------------------------------------------"
pacman -Syu --noconfirm \
	clang             \
	cmake             \
	double-conversion \
	git               \
	glfw              \
	glm               \
	kvantum           \
	lxqt-qtplugin     \
	openmp            \
	qt6-5compat       \
	qt6-base          \
	qt6-declarative   \
	qt6-location      \
	qt6-multimedia    \
	qt6-positioning   \
	qt6-remoteobjects \
	qt6-sensors       \
	qt6-svg           \
	qt6-wayland       \
	qt6ct             \
	tslib             \
	xcb-util-image    \
	xcb-util-keysyms

echo "Installing debloated packages..."
echo "---------------------------------------------------------------"
get-debloated-pkgs --add-common --prefer-nano ffmpeg-nano

# Comment this out if you need an AUR package
#make-aur-package PACKAGENAME

# If the application needs to be manually built that has to be done down here
echo "Building osmin..."
echo "---------------------------------------------------------------"
git clone --recurse-submodules https://github.com/janbar/osmin.git osmin && (
	cd osmin
	TAG=$(git tag --sort=-v:refname | grep -vi 'rc\|alpha' | head -1)
	git checkout "$TAG"
	git submodule update --force --recursive
	echo "$TAG" > ~/version

	cmake -B build                   \
		-DCMAKE_BUILD_TYPE=Release   \
		-DCMAKE_INSTALL_PREFIX=/usr  \
		-DCMAKE_C_COMPILER=clang     \
		-DCMAKE_CXX_COMPILER=clang++
	cmake --build build -j"$(nproc)"
	cmake --install build
)

# Note that when building manually, you want to output the version of the
# application to a ~/version file and remove VERSION from make-appimage.sh
