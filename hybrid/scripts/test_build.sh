#!/bin/bash

# XXX: Add option to clean up on error
# XXX: Add command line option for this
BE_INTERACTIVE=0

# XXX: Allow user to specify app(s) to test
FLUORE_APPS="cwebp-0.3.1 cwebp-0.5.0 cwebp-0.6.0
             jasper-1.900.1 mtpaint-3.40
             display-6.5.2-8 display-7.0.2
             ffmpeg-3.1.2 guetzli-1.0.1 aseprite-0.9.5
             viewnior-1.4 feh-2.9.3 aplay-1.0.25
             vlc-0.8.6h"
DFSAN_APPS="cwebp-0.3.1 cwebp-0.5.0 cwebp-0.6.0
            jasper-1.900.1
            display-7.0.2
            feh-2.9.3"

# Apps which we can't build at the moment due to bugs
NOT_BUILDABLE_APPS="vlc-2.2.4"

TEST_FOLDER="_test"

usage() {
    echo "USAGE: $0 [options]"
    echo ""
    echo "Options"
    echo "    -b:   Run build test (default)"
    echo "    -u:   Run unpack test"
    echo "    -c:   Remove test folder from all apps"
}

# Builds the passed app for the passed target (fluore/dfsan)
build_app() {
    if [ $# -ne 2 ]; then
        echo "Not enough arguments to build"
        return 1
    fi

    app="$1"
    target="$2"

    test_folder="$TEST_FOLDER"_"$target"

    echo "> Building $app for $target into $test_folder..."

    (cd "$app" && cp -r base "$test_folder")
    (cd "$app/$test_folder" && COMFORT_RUNNER="$target" make -j8)
    if [ $? -ne 0 ]; then
        echo "Build failed for $app, see output above"
        return 1
    fi

    # Check that we have a binary
    exe=`cat $app/$test_folder/exe_name`
    if [ ! -e $app/$test_folder/install/bin/$exe ]
    then
        echo "Failed on $app can't find $exe"
        echo "Here's what's on the bin folder"
        ls $app/$test_folder/install/bin
        return 1
    fi

    # Now run ldd on the binary and let the user figure out if it's okay
    # before continuing.
    # This lets the user catch weird issues with the build system
    # (e.g. app linking with the system zlib instead of the one we provided)
    echo "===================================================="
    echo "ldd Output"
    echo "===================================================="
    LD_LIBRARY_PATH=`pwd`/$app/$test_folder/install/lib ldd $app/$test_folder/install/bin/$exe
    if [ $BE_INTERACTIVE -ne 0 ]; then
        read -p "ldd output looks good? " answer
        if [ x$answer != "xy" ]; then
            echo "Aborting due to bad ldd output on $app"
            return 1
        fi
    fi
    return 0
}

build() {
    echo "Building fluore apps..."
    for i in $FLUORE_APPS
    do
        build_app "$i" "fluore" || return 1
    done
    for i in $DFSAN_APPS
    do
        build_app "$i" "dfsan" || return 1
    done
    return 0
}

unpack() {
    echo "Unpacking fluore apps..."
    test_folder="$TEST_FOLDER"_fluore
    for i in $FLUORE_APPS
    do
        echo "> Unpacking $i"
        (cd $i && cp -r base "$test_folder" && cd "$test_folder" && COMFORT_RUNNER="fluore" make unpack || echo "Couldn't unpack $i" && return 1)
    done

    echo "Unpacking dfsan apps..."
    test_folder="$TEST_FOLDER"_dfsan
    for i in $DFSAN_APPS
    do
        echo "> Unpacking $i"
        (cd $i && cp -r base "$test_folder" && cd "$test_folder" && COMFORT_RUNNER="dfsan" make unpack || echo "Couldn't unpack $i" && return 1)
    done

    echo "Unpacking non-buildable apps..."
    test_folder="$TEST_FOLDER"_foobar
    for i in $NOT_BUILDABLE_APPS
    do
        echo "> Unpacking $i"
        (cd $i && cp -r base "$test_folder" && cd "$test_folder" && COMFORT_RUNNER="fluore" make unpack || echo "Couldn't unpack $i" && return 1)
    done
    return 0
}

clean() {
    echo "Cleaning fluore apps..."
    test_folder="$TEST_FOLDER"_fluore
    for i in $FLUORE_APPS
    do
        if [ ! -d "$i/$test_folder" ]; then
            echo "No test folder for $i, not cleaning"
            continue
        fi
        echo "> Cleaning $i"
        (cd $i/"$test_folder" && COMFORT_RUNNER="fluore" make clean && cd .. && rm -rf "$test_folder" || echo "Couldn't clean $i" && return 1)
    done

    echo "Cleaning dfsan apps..."
    test_folder="$TEST_FOLDER"_dfsan
    for i in $DFSAN_APPS
    do
        if [ ! -d "$i/$test_folder" ]; then
            echo "No test folder for $i, not cleaning"
            continue
        fi
        echo "> Cleaning $i"
        (cd $i/"$test_folder" && COMFORT_RUNNER="dfsan" make clean && cd .. && rm -rf "$test_folder" || echo "Couldn't clean $i" && return 1)
    done

    echo "Cleaning non-buildable apps..."
    test_folder="$TEST_FOLDER"_foobar
    for i in $NOT_BUILDABLE_APPS
    do
        if [ ! -d "$i/$test_folder" ]; then
            echo "No test folder for $i, not cleaning"
            continue
        fi
        echo "> Cleaning $i"
        (cd $i/"$test_folder" && COMFORT_RUNNER="fluore" make clean && cd .. && rm -rf "$test_folder" || echo "Couldn't clean $i" && return 1)
    done
    return 0
}

# With no options we just do build
if [ x$1 == x"" ]; then
    build
    exit $?
fi

TEMP=`getopt -o buch -l build,unpack,clean,help -n $0 -- "$@"`

if [ $? != 0 ]; then
    echo "Didn't work, try --help" >&2
    exit 1
fi

eval set -- "$TEMP"
unset TEMP

while true; do
    case "$1" in
        -b|--build)
            build
            exit $?
        ;;
        -u|--unpack)
            unpack
            exit $?
        ;;
        -c|--clean)
            clean
            exit $?
        ;;
        -h|--help)
            usage $@
            exit 0
        ;;
        --)
            shift
            break
        ;;
        *)
            echo "Something went wrong" >&2
            usage "$0"
            exit 1
    esac
done

echo "ERROR: You passed an invalid command"
echo ""
usage $0
exit 1
