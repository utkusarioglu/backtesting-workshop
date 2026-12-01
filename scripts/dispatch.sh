git add . && git commit -m "Testlang" && git push
gh workflow run LangTest --ref $(git branch --show-current)
echo "sleeping for 10"
sleep 10
gh run watch $(gh run list --json databaseId -q '.[0].databaseId')
gh run view $(gh run list --json databaseId -q '.[0].databaseId') --log > failed.log

curr_date="$(date '+%Y-%m-%d %H:%m:%S')"
gh run download -n TestOutput -D ".artifacts/${curr_date}"
