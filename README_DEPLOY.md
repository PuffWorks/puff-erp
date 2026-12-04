# PUFF·AIM·ERP V1.6.1 Linux 部署说明

本包包含 ERP Web 前端、Linux x86_64 后端、数据库迁移 001–111、单据编号切换工具，以及 systemd 和 Nginx 配置模板。目标环境为 Linux amd64、MySQL 8.0 和 Nginx。启用 Redis 的生产环境需要 Redis 服务及有效的认证配置。

## 校验和解包

```bash
sha256sum -c 'PUFF·AIM·ERPV1.6.1.tar.gz.sha256'
tar -xzf 'PUFF·AIM·ERPV1.6.1.tar.gz'
cd 'PUFF·AIM·ERPV1.6.1'
sha256sum -c SHA256SUMS
```

`backend/config.yaml` 是可编辑的配置模板。原始模板 `backend/config.example.yaml` 纳入包内校验。

## 全新安装

1. 编辑 `backend/config.yaml`，填写 MySQL 连接信息、Redis 认证和至少 32 字符的随机 JWT 密钥。生产配置启用 Redis 时，应用要求 Redis 密码。应用的数据库名、IP 和端口应与下面的导入目标一致。
2. 以 root 在解包目录执行安装。示例使用空库以及同机 MySQL，按目标环境调整连接参数。脚本会提示输入数据库密码，拒绝全量导入已有表的数据库，并在启动服务前准备持久化单据编号。

```bash
DB_MODE=full DB_NAME=hardware_erp_mvp DB_HOST=127.0.0.1 DB_PORT=3306 DB_USER=root \
  bash server_install_or_update.sh
```

3. 标准安装目录为 `/www/wwwroot/hardware-erp`，systemd 服务为 `hardware-erp-api`。按站点域名与证书修改 Nginx 模板，执行 `nginx -t && systemctl reload nginx`。确认 `curl -fsS http://127.0.0.1:8080/readyz` 返回 `OK`。启用公网访问前更改初始化管理员密码并配置本机授权文件。

## 已有环境升级

1. 核对数据库已执行的最高迁移编号并确定首个未执行的迁移，备份数据库、应用文件和运行配置。迁移 109、110 可能重建表或锁表，应安排维护窗口。
2. 暂停所有旧服务节点、导入任务及外部编号写入口，等待在途事务完成。核对历史规则、业务表、Redis 高水位和已发出但尚未落库的号码。可信的额外历史上界应在迁移 108 建表后登记到 `number_allocations` 并推进 `number_sequences`。无法确认历史号码时保持停写，按编号切换手册处理。
3. 标准安装且生产库已执行 104 时，确认没有待补登记的历史记录后，执行以下命令。若已执行至其他编号，把 `MIGRATION_FROM` 改为实际首个未执行的编号。安装脚本会先备份应用，在运行增量前备份数据库，并在启动新版服务前执行编号切换。

```bash
NUMBERGEN_HISTORY_VERIFIED=1 DB_MODE=migrate MIGRATION_FROM=105 MIGRATION_TO=111 \
  DB_NAME=hardware_erp_mvp DB_HOST=127.0.0.1 DB_PORT=3306 DB_USER=root \
  bash server_install_or_update.sh
```

若需先补登记历史号，或使用自定义部署目录或进程管理器，在维护窗口先用 `database/apply_migrations.sh` 执行缺失的增量并完成编号核账。脚本使用相同的 `DB_NAME`、`DB_USER`、`DB_HOST`、`DB_PORT`、`MIGRATION_FROM` 和 `MIGRATION_TO` 变量。数据库已到 111 的标准安装可以沿用上面的安装命令，将 `DB_MODE` 改为 `skip`，并在执行前单独完成数据库备份。

自定义安装使用应用现有工作目录和配置，先运行编号工具的只读检查，再在所有旧写节点停止且未落库编号全部核对后执行切换。使用解包目录中的工具绝对路径，将下面的路径替换为实际路径。

```bash
cd /path/to/current/backend
/path/to/package/backend/numbergen-cutover -config "$PWD/config.yaml"
/path/to/package/backend/numbergen-cutover -config "$PWD/config.yaml" \
  -apply -writers-stopped -unrecorded-accounted
```

通过切换后，在原部署目录更新后端文件和前端静态文件。保留原运行配置、授权、水印密钥、上传目录和 Nginx 站点配置。先发布静态资源，再切换入口页。启动新版服务后检查 `/readyz`、前端登录、静态资源及受控业务单据发号，确认通过后恢复写入口。

## 回退与排查

标准安装默认在 `/www/backup/hardware-erp` 保存文件备份，增量脚本另存 SQL 备份。迁移失败后先检查已完成的语句和编号切换状态，MySQL DDL 可能已提交。新版开始发号后，回退前应保留已发记录并重新核对高水位，避免恢复旧算法后重复发号。详细操作见 [编号切换与回退手册](backend/docs/numbering-cutover.md)。
