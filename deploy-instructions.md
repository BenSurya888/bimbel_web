# CloudFormation Deployment Instructions

## Deploy the Stack
```bash
aws cloudformation create-stack --stack-name bimbel-aiueo-stack --template-body file://server.yaml --capabilities CAPABILITY_IAM
```

## Check Stack Status
```bash
aws cloudformation describe-stacks --stack-name bimbel-aiueo-stack
```

## Get Stack Outputs
```bash
aws cloudformation describe-stacks --stack-name bimbel-aiueo-stack --query 'Stacks[0].Outputs'
```

## Update Stack
```bash
aws cloudformation update-stack \
  --stack-name bimbel-aiueo-stack \
  --template-body file://server.yaml \
  --parameters \
    ParameterKey=KeyName,ParameterValue=key-08e8c8b999aa6b5f4 \
    ParameterKey=InstanceType,ParameterValue=t3.small \
    ParameterKey=AMIId,ParameterValue=ami-08da8e864e9b60047 \
    ParameterKey=HostedZoneId,ParameterValue=Z041824514XTZ2LF9LNLE \
    ParameterKey=DomainName,ParameterValue=bimbelaiueo.soberdev.net
```

## Delete Stack
```bash
aws cloudformation delete-stack --stack-name bimbel-aiueo-stack
```

## SSH into the instance
After deployment, get the public IP:
```bash
aws cloudformation describe-stacks --stack-name bimbel-aiueo-stack --query 'Stacks[0].Outputs[?OutputKey==`ElasticIP`].OutputValue' --output text
```

Then SSH:
```bash
ssh -i ~/.ssh/your-key.pem ec2-user@<elastic-ip>
```