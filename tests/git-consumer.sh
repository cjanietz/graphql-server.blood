#!/bin/sh
# Run from a checkout of the revision under test.
set -eu
cd "$(dirname "$0")/.."
source_url=${1:?expected Git URL}
revision=${2:?expected full commit SHA}
parser=$(awk -F '"' '/commit:/{print $2}' package.lock)
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
cp examples/query.blood.example "$dir/query_tests.blood"
cd "$dir"
echo 'Package { name: "client" }' > package.blood
blood pkg add "$source_url" --name=graphql_server --rev="$revision"
blood pkg lock
awk -F '"' -v server="$revision" -v parser="$parser" '
    /name:/ { name=$2; count++ }
    /commit:/ && name=="graphql_server" && $2==server { core=1 }
    /commit:/ && name=="graphql" && $2==parser { syntax=1 }
    END { exit !(count==2 && core && syntax) }
' package.lock
cp package.lock before.lock
check_query() {
    blood --frozen test -k 'consumer greeting' >results || { cat results; exit 1; }
    cat results
    grep -q 'passed=1 ' results
}
blood check
check_query
blood pkg lock --offline
check_query
cmp before.lock package.lock
