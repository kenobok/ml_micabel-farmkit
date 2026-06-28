USERNAME="kenobok"
read -p "Repo name: " REPO


git init
git add .
git commit -m "initial"
git branch -M main
git remote add origin https://github.com/$USERNAME/$REPO
git push -u origin main
