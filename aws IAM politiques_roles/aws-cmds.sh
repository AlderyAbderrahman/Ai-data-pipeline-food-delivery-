


#This skips AssumeRole, the step that is failing. Snowflake uses an AWS user's keys to read the bucket directly. It's less secure, but fine for practice.

Create a user with read access (CloudShell)

bash
cat > policy.json << 'EOF'
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": ["s3:GetObject", "s3:GetObjectVersion"],
      "Resource": "arn:aws:s3:::data-livraison-app-pipeline/*"
    },
    {
      "Effect": "Allow",
      "Action": ["s3:ListBucket", "s3:GetBucketLocation"],
      "Resource": "arn:aws:s3:::data-livraison-app-pipeline"
    }
  ]
}
EOF

aws iam create-user --user-name snowflake-practice
aws iam put-user-policy --user-name snowflake-practice --policy-name s3-read --policy-document file://policy.json
aws iam create-access-key --user-name snowflake-practice

#when u finish the project : 
aws iam delete-access-key --user-name snowflake-practice --access-key-id YOUR_ACCESS_KEY_ID
aws iam delete-user-policy --user-name snowflake-practice --policy-name s3-read
aws iam delete-user --user-name snowflake-practice

#show the account id 
aws sts get-caller-identity --query "Account" --output text
