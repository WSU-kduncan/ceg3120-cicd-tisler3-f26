# Project 7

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
