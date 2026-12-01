git add . && git commit -m "Test: Dispatch" && git push
gh workflow run Dispatch --ref $(git branch --show-current)
echo "sleeping for 10"
sleep 10
gh run watch $(gh run list --json databaseId -q '.[0].databaseId')
rm failed.log
gh run view $(gh run list --json databaseId -q '.[0].databaseId') --log > failed.log

curr_date="$(date '+%Y-%m-%d %H:%m:%S')"
gh run download -n TestOutput -D ".artifacts/${curr_date}"
