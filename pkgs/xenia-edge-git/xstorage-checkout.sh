# Keep the tree's filenames without keeping .git or fetching title blobs.
git -C "$dir" rev-parse HEAD > "$dir/.xstorage-tree" &&
    git -C "$dir" ls-tree -rz --name-only HEAD >> "$dir/.xstorage-tree" || exit 1
