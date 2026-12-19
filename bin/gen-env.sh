#!/usr/bin/env bash
# 生成统一凭据文件。生成结果落在 env/<mode>.env，已在 .gitignore 里，不进仓库。
#
#   bin/gen-env.sh dev    研发/测试：固定统一口令，十套系统共用，避免来回切账号
#   bin/gen-env.sh prod   生产：每个值用 openssl 随机生成 24 字节，单机保存
#
# 覆盖已存在的文件前会备份为 .bak-<时间戳>，不会静默丢失。
set -euo pipefail

mode="${1:-dev}"
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
out="$root/env/${mode}.env"

case "$mode" in
  dev|test)
    # 研发/测试统一口令：只在本机与内网使用，不用于任何对外环境
    cat > /tmp/boom-env.$$ <<'EOF'
BOOM_DB_USERNAME=boom
BOOM_DB_PASSWORD=admin123456
BOOM_REDIS_PASSWORD=admin123456
BOOM_MQ_USERNAME=boom
BOOM_MQ_PASSWORD=admin123456
BOOM_NACOS_USERNAME=nacos
BOOM_NACOS_PASSWORD=admin123456
BOOM_SEATA_USERNAME=seata
BOOM_SEATA_PASSWORD=admin123456
BOOM_OSS_AK=boomdev
BOOM_OSS_SK=admin123456
BOOM_MAIL_USERNAME=boom@dev.local
BOOM_MAIL_PASSWORD=admin123456
BOOM_DOC_USERNAME=boom
BOOM_DOC_PASSWORD=admin123456
BOOM_ADMIN_USERNAME=admin
BOOM_ADMIN_PASSWORD=admin123456
BOOM_JWT_SECRET=admin123456
EOF
    ;;
  prod)
    gen() { openssl rand -base64 24 | tr -d '\n/+=' | cut -c1-24; }
    {
      echo "BOOM_DB_USERNAME=boom"
      echo "BOOM_DB_PASSWORD=$(gen)"
      echo "BOOM_REDIS_PASSWORD=$(gen)"
      echo "BOOM_MQ_USERNAME=boom"
      echo "BOOM_MQ_PASSWORD=$(gen)"
      echo "BOOM_NACOS_USERNAME=nacos"
      echo "BOOM_NACOS_PASSWORD=$(gen)"
      echo "BOOM_SEATA_USERNAME=seata"
      echo "BOOM_SEATA_PASSWORD=$(gen)"
      echo "BOOM_OSS_AK=boomprod"
      echo "BOOM_OSS_SK=$(gen)"
      echo "BOOM_MAIL_USERNAME=boom@prod.local"
      echo "BOOM_MAIL_PASSWORD=$(gen)"
      echo "BOOM_DOC_USERNAME=boom"
      echo "BOOM_DOC_PASSWORD=$(gen)"
      echo "BOOM_ADMIN_USERNAME=admin"
      echo "BOOM_ADMIN_PASSWORD=$(gen)"
      echo "BOOM_JWT_SECRET=$(openssl rand -hex 32)"
    } > /tmp/boom-env.$$
    ;;
  *)
    echo "用法：bin/gen-env.sh dev|prod" >&2
    exit 2
    ;;
esac

mkdir -p "$root/env"
if [ -f "$out" ]; then
  cp "$out" "$out.bak-$(date +%Y%m%d%H%M%S)"
  echo "已备份原文件"
fi
mv /tmp/boom-env.$$ "$out"
chmod 600 "$out"

echo "已生成 $out（权限 600）"
case "$mode" in
  dev|test) echo "研发统一口令：用户名 boom / 口令 admin123456（管理后台 admin / 同口令）" ;;
  prod) echo "生产口令已随机生成，仅存在本机 $out，请自行备份到密钥管理工具" ;;
esac
