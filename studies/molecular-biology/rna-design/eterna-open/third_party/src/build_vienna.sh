#!/bin/sh
# clang needs one diagnostic of the bundled dlib switched off (CXXFLAGS); no source file of the stock build is changed.
# Local builds of ViennaRNA 2.6.4 (official release tarball):  stock, and a second one whose only change is MAXLOOP 30 -> 400.
#   build_vienna.sh stock|uncapped          Installs to ../vienna-2.6.4 or ../vienna-2.6.4-maxloop400.   Author: Pomirleanu Vlad-Andrei
set -eu
cd "$(dirname "$0")"; here=$(pwd)
[ "$(shasum -a 256 ViennaRNA-2.6.4.tar.gz | cut -c1-64)" = 3a997a6aa6a3ce1af4898aa559acb053e820aa74bac06ef7726b9aa97a053788 ]
case "$1" in stock) out=vienna-2.6.4 ;; uncapped) out=vienna-2.6.4-maxloop400 ;; *) exit 2 ;; esac
rm -rf "build-$1"; mkdir "build-$1"; tar xzf ViennaRNA-2.6.4.tar.gz -C "build-$1"; cd "build-$1/ViennaRNA-2.6.4"
if [ "$1" = uncapped ]; then sed -i '' -E 's/^(#define[[:space:]]+MAXLOOP[[:space:]]+)30/\1400/' src/ViennaRNA/params/constants.h; grep -n 'define.*MAXLOOP' src/ViennaRNA/params/constants.h; fi
CXXFLAGS="-O2 -Wno-missing-template-arg-list-after-template-kw -Wno-error" CFLAGS="-O2" ./configure --prefix="$here/../$out" --without-perl --without-python --without-python2 --without-kinfold --without-forester --without-rnalocmin --without-rnaxplorer --without-doc --without-tutorial --without-cla --without-gsl --without-swig --disable-lto --disable-openmp --disable-unittests > configure.out 2>&1
make -j8 > make.out 2>&1; make -C src install > install.out 2>&1
"$here/../$out/bin/RNAfold" --version
