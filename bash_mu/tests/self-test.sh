#!/bin/bash
# self-test.sh – اختبارات ذاتية للتحقق من الوظائف

export HOME=/tmp  # For testing
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Load the functions
source "$SCRIPT_DIR/functions.sh" 2>/dev/null || { echo "❌ Failed to load functions"; exit 1; }

echo "🧪 Running self-tests for functions-suite..."

# Test 1: Check if core files are sourced
if declare -f print_msg > /dev/null; then
    print_msg "$GREEN" "✅ Core utils loaded"
else
    echo "❌ Core utils not loaded"
    exit 1
fi

# Test 2: Check dls command
if declare -f dls > /dev/null; then
    print_msg "$GREEN" "✅ dls command available"
else
    echo "❌ dls not available"
    exit 1
fi

# Test 3: Check pm command
if declare -f pm > /dev/null; then
    print_msg "$GREEN" "✅ pm command available"
else
    echo "❌ pm not available"
    exit 1
fi

# Test 4: Check fs command
if declare -f fs > /dev/null; then
    print_msg "$GREEN" "✅ fs command available"
else
    echo "❌ fs not available"
    exit 1
fi

# Test 5: Check extract command
if declare -f extract > /dev/null; then
    print_msg "$GREEN" "✅ extract command available"
else
    echo "❌ extract not available"
    exit 1
fi

# Test 6: Check mkcd command
if declare -f mkcd > /dev/null; then
    print_msg "$GREEN" "✅ mkcd command available"
else
    echo "❌ mkcd not available"
    exit 1
fi

# Test 7: Check cache functions
if declare -f cache_get > /dev/null && declare -f cache_set > /dev/null; then
    print_msg "$GREEN" "✅ Cache functions available"
else
    echo "❌ Cache functions not available"
    exit 1
fi

# Test 8: Test cache functionality (simple)
cache_set "test_key" "test_value"
cached_value=$(cache_get "test_key")
if [[ "$cached_value" == "test_value" ]]; then
    print_msg "$GREEN" "✅ Cache functionality works"
else
    echo "❌ Cache functionality failed"
    exit 1
fi

# Test 9: Check grep_enhanced command
if declare -f grep_enhanced > /dev/null; then
    print_msg "$GREEN" "✅ grep_enhanced command available"
else
    echo "❌ grep_enhanced not available"
    exit 1
fi

print_msg "$GREEN" "🎉 All tests passed!"
exit 0