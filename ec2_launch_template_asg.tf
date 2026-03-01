# Get the latest Amazon Linux 2023 AMI
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Launch template for the application Ec2 instances
resource "aws_launch_template" "launch_template_ec2" {
  name          = "${var.environment}-ec2-launch-template"
  image_id      = data.aws_ami.amazon_linux.id #var.ec2_ami
  instance_type = var.instance_type
  iam_instance_profile {
    name = aws_iam_instance_profile.ec2_ssm_profile.name
  }
  network_interfaces {
    device_index    = 0
    associate_public_ip_address = false
    security_groups = [aws_security_group.app_security_group.id]
  }
  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = "${var.environment}-asg-ec2"
      Tier = "application"
    }
  }
  user_data = base64encode(templatefile("${path.module}/user_data.sh", {
    db_host     = aws_db_instance.db_instance.address
    db_name     = var.db_name
    db_username = var.db_username
    db_password = var.db_password
  })) #filebase64("user_data.sh")
}

# Auto Scaling Group
resource "aws_autoscaling_group" "auto_scaling_group" {
  name             = "${var.environment}-app-asg"
  desired_capacity = var.desired_instance_count #4
  max_size         = var.max_instance_count #5
  min_size         = var.min_instance_count     #3
  vpc_zone_identifier = flatten([
    aws_subnet.private_subnet.*.id,
  ])
  target_group_arns = [
    aws_lb_target_group.app_target_group.arn,
  ]
  launch_template {
    id      = aws_launch_template.launch_template_ec2.id
    version = "$Latest"
  }
  tag {
    key                 = "Name"
    value               = "${var.environment}-app"
    propagate_at_launch = true
  }
}

# Auto Scaling Policy - scale based on CPU
resource "aws_autoscaling_policy" "cpu" {
  name                   = "${var.environment}-cpu-policy"
  autoscaling_group_name = aws_autoscaling_group.auto_scaling_group.name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    target_value = 70.0
  }
}