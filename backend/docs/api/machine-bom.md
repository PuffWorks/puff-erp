# 整机 BOM V1A / V1B API

前缀 `/api/v1`；沿用系统认证、license、权限与统一 `{code,message,data,request_id}` 响应。金额/数量用十进制字符串。

## 查询与维护

| 方法 | 路径 | 权限与行为 |
|---|---|---|
| GET | /bom/status | 登录后查询新增入口是否开启；不查询业务库 |
| GET | /machine-platforms | 主数据查看/管理或销售/报价录入权限；keyword、status、page、page_size |
| GET | /machine-platforms/:id、/:id/config-options | 平台详情，含槽位/白名单元数据与版本 |
| POST/PUT | /machine-platforms、/:id | bom:platform:manage；整体保存 slots[].options[]；更新带 expected_version |
| DELETE | /machine-platforms/:id | 停用并递增版本，不物理删除历史配置 |
| GET | /machine-platforms/:id/candidates | slot_code、keyword、brand_id、page/page_size；候选分页，仅返回白名单有效可销售 SKU |
| GET | /bom-templates、/:id | 查询模板，列表可按 platform_id、status 过滤 |
| POST/PUT | /bom-templates、/:id | bom:template:manage；更新带 expected_version，config 为共用配置输入 |
| DELETE | /bom-templates/:id | 停用模板 |
| POST | /bom-templates/:id/apply | 返回 config 与 platform_changed；只读，不下单 |
| POST | /bom/preview、/bom/validate | 销售/报价录入或主数据管理权限；输入 configs[]、tax_rate；只读编译与校验 |
| POST | /bom-overrides/approve | bom:override；主管本人、原单数据范围、草稿、版本及摘要一致时才授权 |
| GET | /sales-orders/:id/configs、/quotations/:id/configs | 继承原单读权限和数据范围，返回安全配置视图 |

主数据采用平台聚合编辑，无独立可选件写接口。维护人员使用通用 SKU 选择器还需要原有 sku:list 权限。

## 单据输入扩展

现有销售/报价 POST、PUT 扩展 `configs[]`、`order_type`、`expected_business_version`。旧纯配件请求有效。新请求 items[] 仅放独立配件，BOM 子件只在 configs[].components[] 内提交。

ConfigInput：config_key、platform_id、expected_platform_version、template_id?、template_version?、machine_qty、price_mode(sum/uniform)、uniform_unit_amount、components[]。

ComponentInput：row_key、slot_code、sku_id、qty_per_machine、reference_unit_price、discount_rate、source(manual/template/platform_default/explicit_text)、recognition?、remark。sku_name/sku_spec/brand_name 为展示字段，后端重新读取并覆盖，不信任客户端内容。

preview 返回每套 config、platform_name、lines[]、issues[]、total_amount、validation_digest。SKU 成本和利润仅按对应权限返回；不返回完整 SKU 对象或配置原始存储 JSON。

issues[].severity 为 warning / overridable / blocking。预览成功不等于可提交，提交/确认/转单必须重新校验。硬错误不能主管覆盖，未认证件/推荐布局偏离可以授权。

授权输入：business_type(sales_order/quotation)、business_id、expected_business_version、config_key、expected_config_digest、reason。approver_id 从会话取。报价授权不复制为订单授权；配置修改或规则变更需重新确认。

现有单据详情增加 configs、order_type、business_version、bom_unavailable；已展开 items 仍保留原数量与金额字段，并有 LineMeta。前端不能将 configs 总额与展开 items 再相加。

只有 BOM 保存/编辑使用新入口开关，默认关闭。已有配置读单和既有履约链路保留。若 BOM 快照读取失败，前端应禁止覆盖保存。

## 边界

首期规则校验不保证覆盖所有硬件工程条件，未知功耗必须有警告。统一价为单台折后金额、同一税率/币种、4 位精度、大于零，额外要求 bom:uniformPrice。

## V1B 文本识别与确认

`GET /bom/status` 返回 `{enabled,parse_enabled}`；后者要求同时开启 `MACHINE_BOM_ENABLED` 和 `MACHINE_BOM_PARSE_ENABLED`，默认关闭。

以下三个 POST 接口都要求 `bom:parse`，并拥有 `sales:create/sales:update/quotation:create/quotation:update/bom:platform:manage` 之一。开关关闭返回 409，缺权限返回 403。均只读，不创建订单、采购或库存记录。

### POST /bom/parse

```json
{"text":"16条32G DDR4内存","platform_id":1,"machine_qty":"2","quantity_scope":"total"}
```

text 为 1–20000 Unicode 字符、最多 200 片段；platform_id=0 可推断平台。machine_qty 为正整数，空值按 1；quantity_scope 为 per_machine 或 total，空值返回需要人工选择的 blocking issue。

返回 `parser_version`、`catalog_revision`、`text_hash`、`platform_id/platform_version`、`platform_candidates[]`、`rows[]`、`headers[]`、`unmatched[]`、`missing_required[]`、`issues[]`。headers 仅包含明确平台标题片段；未识别内容不得消失。

row 字段：`key/raw/span`、`slot_code`、`spec`（归一化规格字典）、`quantity`（原文件数）、`qty_per_machine`、`quantity_source`（explicit/inferred/ambiguous）、`brand_hint/brand_hint_id`、`selected_brand_id`、`brand_source`（explicit_text/unique_candidate）、`selected_sku_id:null`、`candidate_groups[]`、`confidence/match_method`、`issues[]`。span 是原文 Unicode code point 的 [start,end)，key 绑定全文摘要与 span，改原文后必须重新识别。

candidate_groups 为 `{brand_id,brand_name,total,candidates[]}`，每品牌最多内联 5 个展示样本，total 表示真实候选数。SKU 样本仅包含 `sku_id/sku_name/sku_spec/brand_id/brand_name/slot_code/sales_price`，无成本或采购价。超过 100 品牌明确要求细化规格；主数据容量为 1000 平台、品牌/规格/别名各 5000、有效白名单候选 10000，超过则报错，不截断后继续确认。

### POST /bom/parse/candidates

```json
{"text":"16条32G DDR4内存","platform_id":1,"machine_qty":"2","quantity_scope":"total","expected_catalog_revision":"<parse返回摘要>","row_key":"<rows[].key>","brand_id":1,"keyword":"","page":1,"page_size":50}
```

返回 `{list,total,page,page_size,catalog_revision}`，page_size 上限 100；重新解析该行并按当前平台白名单、规格、品牌筛选。分页可查询内联样本以外的 SKU，确认按完整候选集合复核。

### POST /bom/parse/confirm

```json
{
  "text":"16条32G DDR4内存",
  "platform_id":1,"machine_qty":"2","quantity_scope":"total",
  "expected_catalog_revision":"<parse返回摘要>",
  "config_key":"client-config-key","tax_rate":"0.13",
  "selections":[{"row_key":"<rows[].key>","brand_id":1,"sku_id":12,"quantity":"16","confirmed":true}],
  "ignored":[]
}
```

每个 row 都必须出现在 selections 中；品牌、唯一 SKU、数量、confirmed 都要明确。可以编辑识别数量，但服务端重新计算单台用量，不信任 qty_per_machine。忽略 row 改为 `{row_key,sku_id:0,ignore_reason:"至少两字原因"}`；unmatched 每项须在 ignored 中给 `{key,reason}`。原因最多 500 字，不能全部忽略、重复或注入别的片段键。明确平台冲突/多平台及否定或冲突型号表达须修正文本后再确认。

返回 `{config,preview}`，preview 与配置器 Compile 的安全视图一致。config 使用 price_mode=sum，组件为 source=explicit_text；导入现有配置器时保留当前计价选择。服务端复核目录摘要、品牌/SKU 和完整白名单候选；过期返回 409 `BOM_PARSE_CATALOG_CHANGED`，无效选择/数量返回 400。售价单独变更不改变目录摘要，确认读当前售价。兼容/必填 blocking 可以在 preview 中返回以便修正草稿，正式提交始终经过 Guard。

recognition 包含原文片段/span、解析器/目录修订/文本摘要、确认品牌/SKU、数量范围/原数量/确认单台数量/台数和 confirmed。config.parse_provenance 记录忽略键与原因。后续编辑部件应转为 manual 并清除 recognition；生成公共模板会剥离所有识别证据。不得将客户端的确认标记当作提交校验结论。

## V1B 规格与别名字典

| 方法 | 路径 | 行为 |
|---|---|---|
| GET/POST | /bom-specifications | 分页/新增规范规格 |
| PUT/DELETE | /bom-specifications/:id | 更新/停用并递增版本 |
| GET/POST | /bom-aliases | 分页/新增作用域别名 |
| PUT/DELETE | /bom-aliases/:id | 更新/停用并递增版本 |
| POST | /bom-aliases/import-preview | `{items:[Alias...]}`，返回 valid/errors/items，无写入 |
| POST | /bom-aliases/import | 重新验证、事务全量导入，最多 500 条，任一失败全部回滚 |

读要求 bom:parse/bom:platform:manage/bom:alias:manage 之一；写要求 bom:alias:manage。更新携带 expected_version，过期 409；维护动作记录操作审计。分页支持 keyword/slot_code/status；别名还支持 platform_id。

Specification：`spec_key,slot_code,display_name,normalized_attrs_json,status`；规格编码和槽位创建后不可更改。attrs 为含 1–32 个标量属性的 JSON 对象，例如 `{"capacity":"32G","memory_type":"DDR4"}`。白名单 options[].spec_key 可空，填写时必须引用同槽位有效规格。

Alias：`alias,slot_code,platform_id,target_type,target_key,status`；norm_alias 服务端生成。platform_id=0 表示全平台；target_type 是 platform/specification/sku/brand。除 specification 使用 spec_key，其余使用目标数字 ID；SKU 别名必须指定槽位，specification 自动继承规格槽位。允许同一别名映射多个目标以保留歧义，禁止同作用域同目标重复。导入不会凭别名创建 SKU、品牌或白名单。

## rules-v2 客户配置表达增强

支持括号外斜杠分段，保护 CPU 参数及规格备选；支持 `*2做RAID1`、`10K*4做RAID6`、`2*GE+4*10GE含模块`、双电源。新增可选 `platform_hint`、row.requirements[] 和 candidate.suggested_quantity。原文仅写“64G内存”时，row.spec.total_capacity=64G、quantity_source=capacity_total、quantity 为空；选择已知单条容量的候选后带出 suggested_quantity，并在确认时复核容量。

parse 仍不选 SKU；前端允许预填唯一品牌下唯一候选供显式确认，歧义候选仍空。确认后将原文及 requirements 写入原有组件 remark，并由单据行保留。RAID 最低数量按单台量校验，不能将整批量当作单台量；网络端口数量不作为网卡张数，含模块关系仍需核对。详细案例和边界见 [增强记录](../../../docs/整机BOM客户配置文本录单增强记录_20261124.md)。
