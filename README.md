# dock-stop

Stop running Docker Compose containers whose project directories are below your
current directory, at any depth. The script uses Compose's recorded project
directory, so custom Compose filenames work too. The current directory and
directory symlinks are outside the search scope.

## Run on Ubuntu Server

Use Bash and a user account with access to the Docker daemon.

```bash
cd /path/to/compose-projects
bash /path/to/dock-stop/dock-stop.sh
```

Docker sends each container its configured shutdown signal and honors its grace
period. Stopped containers, volumes, and bind-mounted files remain available.
The script skips containers configured with `--rm` because Docker can delete
their anonymous volumes on exit. A skip or Docker error produces a nonzero exit
status.
