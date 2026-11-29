#!/bin/zsh
# Runs the unit tests for the protocol parsing.
set -e
cd "$(dirname "$0")"
mkdir -p build
swiftc Sources/BatteryProtocol.swift Sources/LowBatteryAlert.swift Tests/main.swift -o build/tests
./build/tests
