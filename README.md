# CEG3120 - Course Work
Course work for CEG 3120 at Wright State University, Department of Computer Science and Engineering

## Content

* web-content/: The website files
* Dockerfile: Builds the site image 
* .github/workflows/:	Github actions workflow that builds and pushes the image to dockerhub when a version tag is pushed.
* deployment/: The files used on the instance. refresh.sh, hooks.json, and webhook.service.
* images/: Screenshots and the diagram used in the documentation.
* [README-CI.md](README-CI.md)	Continuous integration documentation.
* how the image is built and pushed to DockerHub with GitHub Actions, including the Docker setup, tagging, and workflow configuration.
* [README-CD.md](README-CD.md)	Continuous deployment documentation.
* how the image is deployed to the instance automatically, including the server setup, the refresh script, the webhook listener and service, the GitHub webhook.
