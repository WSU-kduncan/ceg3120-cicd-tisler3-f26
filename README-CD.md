# Project 7

## Project Description
* When I push a version tag to github, the workflow builds a new docker image and pushes it to ddockerhub. Then github pulls the new image to my instance and replaces the running container automatically.

## Tools used
* Github: Used to store the code and the workflow, also sends a webhook when the workflow finishes.
* GitHub Actions:	Used to build the docker image and pushes it to dockerhub when a version tag is pushed.
* DockerHub: Used to store the built image.
* AWS EC2: Used to run the server that has the container.
* Docker: Used to run the site in a container on the instance.

## Diagram

* ![diagram](images/proj7diagram.png)

## Part 1

### Documentation

#### Instance Details
* ami-02fffd5f990bcc920 ubuntu
* 34.193.240.239 elastic ip
* t2.medium (2 vCPU, 4 GB RAM)
* 30 GiB volume
#### Security Group Confuguration
* SSH	22	104.7.240.153/32	Access from my home
* SSH	22	130.108.0.0/16	Access from the Wright State network
* HTTP	80	0.0.0.0/0	Public access to the website
* Custom TCP	9000	104.7.240.153/32	Testing the webhook listener from my home
* Custom TCP	9000	9.234.106.48/28	GitHub webhook delivery
* Custom TCP	9000	9.234.98.160/28	GitHub webhook delivery
* Custom TCP	9000	9.234.98.176/28	GitHub webhook delivery
* Custom TCP	9000	192.30.252.0/22	GitHub webhook delivery
* Custom TCP	9000	185.199.108.0/22	GitHub webhook delivery
* Custom TCP	9000	140.82.112.0/20	GitHub webhook delivery
* Custom TCP	9000	143.55.64.0/20	GitHub webhook delivery

#### Docker Setup

Commands to make sure everything is up to data, and getting dockers key

* sudo apt-get update
* sudo apt-get install -y ca-certificates curl
* sudo install -m 0755 -d /etc/apt/keyrings
* sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
* sudo chmod a+r /etc/apt/keyrings/docker.asc

Getting dockers repository 

* echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo $VERSION_CODENAME) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

Installing docker
* sudo apt-get update
* sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

No more sudo
* sudo usermod -aG docker $USER

run some docker commands to make sure its running like docker hello world

#### Testing

pulling my image

* docker pull cheesecakeischeesy/lb-site:latest

running the container

* docker run -d --name myapp -p 80:80 cheesecakeischeesy/lb-site:latest or docker run -it --rm -p 80:80 cheesecakeischeesy/lb-site:latest
* -d means it runs in the background
* --name myapp is the name of the running container
* -p 80:80 mapping the ports
* -it runs in foreground with terminal
* When testing is over -d is easier to use since the site stays up in the background

To see if its up use docker ps. This will show if its serving the web application

#### Bash Script
* line 4 removes the old container
* line 5 pulls the newest container
* line 6 runs the new container

To test the script run docker ps to get the current container ID, then run the script and check the new container ID with docker ps. This proves a new container was run 
* [deployment/refresh.sh](deployment/refresh.sh)

## Part 2

### Documentation

#### Configuring the webhook listener 

* To install adnanh's webhook use sudo apt-get install -y webhook
* you can verify it installed with webhook -version
* The webhooks definition file consists of one hook. That hook id is "redeploy" which runs refresh.sh. It only runs if it passes four checks, a valid signature, an action is completed, the workflow is "Build and Push Workflow", it concludes in success.
* To verify the file was loaded running webhook -hooks ~/deployment/hooks.json -verbose should show that it found 1 hook and that it loaded redeploy.
* To verify the received payload run journalctl -u webhook -f to watch incoming request live. After an accepted request you can use docker ps to show the new container.
* [deployment/hooks.json](deployment/hooks.json) (generative ai, claude, was used to assist the development of hooks.json)

#### Configuring the webhook service

* The service file starts after network and docker, Then it runs /usr/bin/webhook -hooks /home/ubuntu/deployment/hooks.json -verbose and it will restart if it dies, finally it will start on boot.
* To enable and start the webhook service run sudo systemctl daemon-reload, then sudo systemctl enable --now webhook.
* To verify the webhook service is capturing payloads and triggering bash script use systemctl status webhook to see what is active and enabled. journalctl -u webhook -f shows deliveries.
* [deployment/webhook.service](deployment/webhook.service) (generative ai, claude, was used to assist the development of webhook.service)

## Part 3

### Documentation

#### Configuring a GitHub Webhook

* In github going to your settings you can get to webhooks to set up your webhook.
* make sure to give it your payload URL and your secret.
* The event to use is workflow_runs so it only fires if the workflow is complete.
* The workflow completes after the push is made, so if push was use for the event the workflow would not be checked for completion.
* The release event is also bad to use because it does not check for workflow completion.
* To verify the payload was delivered successfully check github webhooks for the green check, use journalctl -u webhook -n 30 --no-pager on your instance to see the incoming request, and docker ps to see the new container.
* Any request outside of ip range will fail, so send a request outside of range to see it fail.

#### Github webhooks vs Dockerhub webhooks

* The event to sends a payload on github is workflow_run and on dockerhub it's when an image is pushed to the repo
* Github verifies the sender with the secret you gave it, while dockerhub does not verify
* Github is what I would use because it has got better features with the sender verification

## Part 4

### Testing and Proof

1. Instance and Security Group
   * ![image1](images/instanceSG.png)
   * This images shows the security group
2. Docker on the instance
   * ![image2](images/DockerVersion.png)
   * This image shows that docker is on the instance
3. Site from your image
   * ![imag3](images/Screenshot3(1).png)
   * this shows the container
   * ![imag3](images/Screenshot3(2).png)
   * this shows the site is up
4. Refresh script
   * ![image4](images/Screenshot4.png)
   * this shows the before, the ran script, and the after 
5. Restart behavior
    * ![image5](images/Screenshot5.png)
    * this shows the container came back after reboot
6. Hook loaded
    * ![image6](images/Screenshot6.png)
    * this shows that it found the hook 
7. Service
    * ![imag7](images/Screenshot7.png)
    * this shows the service is active and enabled
8. Payload delivery
    * ![image8](images/Screenshot8(1).png)
    * ![image8](images/Screenshot8(2).png)
    * ![image8](images/Screenshot8(3).png)
    * these images show a successful delivery to my instance, and the webhook log shows the matching request from a github ip.
9. Negative test
    * ![image9](images/Screenshot9.png)
    * this shows a request with no valid signature was rejected
10. End to end
    * ![image10](images/Screenshot10(1).png)
    * ![image10](images/Screenshot10(2).png)
    * this shows after a new tag was pushed the webhook triggered and a new container is serving the page (see the before site image at #3)

