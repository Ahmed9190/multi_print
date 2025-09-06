@echo on
echo Test 1
dir pubspec.yaml
echo Test 2
if not exist "pubspec.yaml" (
    echo File not found
) else (
    echo File found
)
echo Test 3