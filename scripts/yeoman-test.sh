#!/usr/bin/env bash

PROJECT_DIR="$(pwd)"
SCENARIOS_DIR="$PROJECT_DIR/scenarios"
GENERATORS_DIR="$PROJECT_DIR/generators"
YO_VERSIONS=("4.3.1" "5.1.0" "6.0.0")

# Color codes
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${YELLOW}=== Running Yeoman scenarios ===${NC}"
echo -e "${BLUE}DEBUG: PROJECT_DIR=$PROJECT_DIR${NC}"
echo -e "${BLUE}DEBUG: SCENARIOS_DIR=$SCENARIOS_DIR${NC}"
echo -e "${BLUE}DEBUG: GENERATORS_DIR=$GENERATORS_DIR${NC}"

# Check if directories exist
if [ ! -d "$SCENARIOS_DIR" ]; then
  echo -e "${RED}ERROR: Scenarios directory not found: $SCENARIOS_DIR${NC}"
  exit 1
fi

if [ ! -d "$GENERATORS_DIR" ]; then
  echo -e "${RED}ERROR: Generators directory not found: $GENERATORS_DIR${NC}"
  exit 1
fi

echo -e "${BLUE}DEBUG: Looking for scenario files in: $SCENARIOS_DIR/*.md${NC}"
ls -la "$SCENARIOS_DIR"/*.md 2>/dev/null || echo -e "${YELLOW}No .md files found in scenarios directory${NC}"

for scenario_file in "$SCENARIOS_DIR"/*.md; do
  echo -e "${BLUE}DEBUG: Processing file: $scenario_file${NC}"
  
  # Check if the glob matched any files
  if [ ! -f "$scenario_file" ]; then
    echo -e "${YELLOW}⚠ No scenario files found matching pattern${NC}"
    break
  fi
  
  scenario_name=$(basename "$scenario_file")
  echo -e "\nProcessing scenario: $scenario_name"

  # Extract generator directory from scenario file
  echo -e "${BLUE}DEBUG: Searching for generator path in $scenario_file${NC}"
  generator_dir=$(grep -Eo 'cd generators/[^[:space:]]+' "$scenario_file" | awk '{print $2}')
  echo -e "${BLUE}DEBUG: Found generator_dir: '$generator_dir'${NC}"
  
  if [ -z "$generator_dir" ]; then
    echo -e "${YELLOW}⚠ Skipping $scenario_name: No generator path found${NC}"
    continue
  fi

  full_generator_path="$PROJECT_DIR/$generator_dir"
  echo -e "${BLUE}DEBUG: Full generator path: $full_generator_path${NC}"
  
  if [ ! -d "$full_generator_path" ]; then
    echo -e "${YELLOW}⚠ Skipping $scenario_name: Generator directory not found ($full_generator_path)${NC}"
    continue
  fi

  generator_name=$(basename "$generator_dir")
  echo -e "${BLUE}DEBUG: Generator name: $generator_name${NC}"

  # npm link the generator
  echo "Linking generator: $generator_dir"
  echo -e "${BLUE}DEBUG: Running 'npm link' in $full_generator_path${NC}"
  (cd "$full_generator_path" && npm link)
  link_status=$?
  echo -e "${BLUE}DEBUG: npm link exit status: $link_status${NC}"

  for yo_version in "${YO_VERSIONS[@]}"; do
    echo -e "\n→ Running $generator_name with yo@$yo_version"
    
    # Create a temporary directory for testing
    test_dir=$(mktemp -d)
    echo -e "${BLUE}DEBUG: Created test directory: $test_dir${NC}"
    cd "$test_dir"
    
    # Run the generator
    cmd="npx -y -p yo@$yo_version -- yo $generator_name"
    echo -e "${BLUE}DEBUG: Running command: $cmd${NC}"
    echo -e "${BLUE}DEBUG: Current directory: $(pwd)${NC}"
    
    npx -y -p "yo@$yo_version" -- yo "$generator_name"
    status=$?
    echo -e "${BLUE}DEBUG: Command exit status: $status${NC}"
    
    if [ $status -eq 0 ]; then
      echo -e "${GREEN}✔ $scenario_name completed successfully with yo@$yo_version${NC}"
      echo -e "${BLUE}Generated files:${NC}"
      ls -la
    else
      echo -e "${RED}❌ $scenario_name FAILED with yo@$yo_version (exit code: $status)${NC}"
    fi
    
    # Clean up test directory
    cd "$PROJECT_DIR"
    rm -rf "$test_dir"
    echo -e "${BLUE}DEBUG: Cleaned up test directory${NC}"
    echo "-----------------------------------"
  done

  # Unlink generator globally to clean up
  echo "Unlinking generator: $generator_name"
  echo -e "${BLUE}DEBUG: Running 'npm unlink -g $generator_name'${NC}"
  npm unlink -g "$generator_name" 2>/dev/null || true
  echo -e "${BLUE}DEBUG: Unlink completed${NC}"
done

echo -e "${YELLOW}=== All scenarios processed ===${NC}"
