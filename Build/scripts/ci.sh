#!/bin/bash
# Define TYPO3 and PHP versions
TYPO3_VERSIONS=("13" "14")
PHP_VERSIONS=("8.2" "8.3" "8.4" "8.5")
# Define output colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No color
# Variable to track the current PHP version
current_php_version=""
# Function to test one parameter set
test_combination() {
    local php_version=$1
    local typo3_version=$2
    echo -e "${YELLOW}========================================${NC}"
    echo -e "${YELLOW}Start tests for PHP $php_version and TYPO3 $typo3_version${NC}"
    echo -e "${YELLOW}========================================${NC}"
    # Set PHP-version if it has changed
    if [[ "$php_version" != "$current_php_version" ]]; then
        echo -e "${YELLOW}Set PHP-version to $php_version...${NC}"
        ddev config --php-version="$php_version" || {
            echo -e "${RED}Error: PHP-version could not be set to $php_version${NC}";
            return 1;
        }
        current_php_version="$php_version"
        # Restart DDEV only if PHP version changed
        echo -e "${YELLOW}Restart DDEV ...${NC}"
        ddev restart || {
            echo -e "${RED}Error: DDEV did not restart${NC}";
            return 1;
        }
    fi
    # Set TYPO3-version in composer.json
    echo -e "${YELLOW}Set TYPO3-version to $typo3_version...${NC}"
    ddev exec composer require --dev "typo3/cms-core:^$typo3_version" --no-update || {
        echo -e "${RED}Error: Unable to set TYPO3-version to $typo3_version${NC}";
        return 1;
    }
    # Setup system with `ddev composer update`
    # @see https://forge.typo3.org/issues/109666
    echo -e "${YELLOW}Running 'ddev composer update --no-plugins && ddev composer update' ...${NC}"
    ddev composer update --no-plugins && ddev composer update || {
        echo -e "${RED}Error: 'ddev composer update --no-plugins && ddev composer update' failed${NC}";
        return 1;
    }
    # Run tests with `ddev composer ci`
    echo -e "${YELLOW}Execute 'ddev composer ci' ...${NC}"
    ddev composer ci || {
        echo -e "${RED}Error: 'ddev composer ci' failed${NC}";
        return 1;
    }
    echo -e "${GREEN}Test for PHP $php_version and TYPO3 $typo3_version successful!${NC}"
}
# Function to checkout main branch
checkout_main_branch() {
    echo -e "${YELLOW}Checking out main branch...${NC}"
    git checkout -f main || {
        echo -e "${RED}Error: Failed to checkout main branch${NC}";
        return 1;
    }
}
# Trap to ensure main branch is checked out on exit
trap checkout_main_branch EXIT
# Main loop
for php_version in "${PHP_VERSIONS[@]}"; do
    for typo3_version in "${TYPO3_VERSIONS[@]}"; do
        test_combination "$php_version" "$typo3_version" || {
            echo -e "${RED}===============================${NC}"
            echo -e "${RED}Test run aborted due to failure${NC}"
            echo -e "${RED}===============================${NC}"
            exit 1;
        }
    done
done
echo -e "${GREEN}===============================${NC}"
echo -e "${GREEN}All tests successful terminate${NC}"
echo -e "${GREEN}===============================${NC}"