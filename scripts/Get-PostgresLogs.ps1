$Name = docker -c u-Boulanger container ls --format '{{.Names}}' | Select-String -Pattern '(?i)postgres$'
docker -c u-Boulanger logs $Name 
