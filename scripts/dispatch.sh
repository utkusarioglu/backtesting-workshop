curr_date="$(date '+%Y-%m-%d %H:%m:%S')"
artifact_path=".artifacts/${curr_date}"
run_name=Dispatch

mkdir -p "${artifact_path}"

git add .
git commit -m "Test: Dispatch"
git push

ref_name="$(git branch --show-current)"
gh workflow run "${run_name}" --ref "${ref_name}"

echo "sleeping for 10..."
sleep 10

database_id=$(gh run list --json databaseId -q '.[0].databaseId')
gh run watch "${database_id}"
gh run view "${database_id}" --log > "${artifact_path}/gh.log"
gh run download -n "${run_name}Artifacts" -D "${artifact_path}"
