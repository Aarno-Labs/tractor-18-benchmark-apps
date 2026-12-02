#!/bin/bash
#
# Downloads and installs a debian package into a folder
#
# Doesn't require root
#
# Usage:
# ./get_deb.sh package_name cache_folder install_folder
#
# XXX: Figure out if we should clean up things on error

if [ $# -ne 3 ]; then
    echo "Usage: ./get_deb.sh package_name cache_folder install_folder"
    exit 1
fi

set -e

package="$1"
cache_folder="`realpath $2`"
install_folder="`realpath $3`"

pushd $cache_folder
if [ ! -e "$package"_*.deb ]; then
    echo "Downloading $package into $cache_folder"
    apt-get download "$package"
else
    echo "Package already downloaded, reusing"
fi
pkg_file="`realpath "$package"_*.deb`"
echo "Got package file $pkg_file"

# make temp folder to unpack the deb and grab the installation files
tmp_folder="$package"_unpack

pwd
echo "Unpacking package to tmp folder $tmp_folder"
mkdir "$tmp_folder"
(cd "$tmp_folder" && ar x "$pkg_file")

echo "Unpacking package to $install_folder"
(cd "$tmp_folder" && tar xf data.tar.xz --strip-components=2 -C "$install_folder")

echo "Running ldconfig"
ldconfig -n "$install_folder"/lib/ "$install_folder"/lib/x86_64-linux-gnu/

echo "Cleaning up"
rm -rf "$tmp_folder"

popd
