#!/usr/bin/env bash

PROJECT_DIR="$(pwd)/yeoman-compat-testing"
SCENARIOS_DIR="$PROJECT_DIR/scenarios"
GENERATORS_DIR="$PROJECT_DIR/generators"
YO_VERSIONS=("4.3.1" "5.1.0" "6.0.0")

# Color codes
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${YELLOW}=== Running Yeoman scenarios ===${NC}"

for scenario_file in "$SCENARIOS_DIR"/*.md; do
  scenario_name=$(basename "$scenario_file")
  echo -e "\nProcessing scenario: $scenario_name"

  # Extract generator directory from scenario file
  generator_dir=$(grep -Eo 'cd generators/[^[:space:]]+' "$scenario_file" | awk '{print $2}')
  if [ -z "$generator_dir" ]; then
    echo -e "${YELLOW}⚠ Skipping $scenario_name: No generator path found${NC}"
    continue
  fi

  full_generator_path="$PROJECT_DIR/$generator_dir"
  if [ ! -d "$full_generator_path" ]; then
    echo -e "${YELLOW}⚠ Skipping $scenario_name: Generator directory not found ($full_generator_path)${NC}"
    continue
  fi

  # npm link the generator
  echo "Linking generator: $generator_dir"
  (cd "$full_generator_path" && npm link)

  for yo_version in "${YO_VERSIONS[@]}"; do
    echo -e "\n→ Running $generator_dir with yo@$yo_version"
     -y -p "yo@$yo_version" -- yo "$(basename "$generator_dir")"
    status=$?
    if [ $status -eq 0 ]; then
      echo -e "${GREEN}✔ $scenario_name completed successfully with yo@$yo_version${NC}"
    else
      echo -e "${RED}❌ $scenario_name FAILED with yo@$yo_version${NC}"
    fi
    echo "-----------------------------------"
  done

  # Unlink generator globally to clean up
  echo "Unlinking generator: $generator_dir"
  (cd "$full_generator_path" && npm unlink -g)
done

echo -e "${YELLOW}=== All scenarios processed ===${NC}"
