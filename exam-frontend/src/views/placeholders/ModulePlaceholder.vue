<script setup lang="ts">
defineProps<{
  title: string
  subtitle: string
}>()
</script>

<template>
  <div class="wrap">
    <div class="badge">模块占位</div>
    <h2 class="we-display title">{{ title }}</h2>
    <p class="sub">{{ subtitle }}</p>
    <div class="panel glass-panel noise">
      <p>
        对应微服务已注册端口与健康检查，可按文档继续补齐 CRUD、权限标识与联调。建议使用网关统一前缀
        <span class="mono">/api/&lt;service&gt;/v1/...</span> 渐进替换本占位页。
      </p>
    </div>
  </div>
</template>

<style scoped lang="scss">
.wrap {
  display: flex;
  flex-direction: column;
  gap: 12px;
}
.badge {
  align-self: flex-start;
  padding: 4px 10px;
  border-radius: 999px;
  border: 1px solid rgba(148, 163, 184, 0.35);
  color: var(--we-muted);
  font-size: 12px;
  letter-spacing: 0.08em;
}
.title {
  margin: 0;
  font-size: 26px;
}
.sub {
  margin: 0;
  color: var(--we-muted);
  max-width: 70ch;
  line-height: 1.7;
}
.panel {
  margin-top: 8px;
  padding: 18px 20px;
  border-radius: 18px;
  color: #e2e8f0;
  line-height: 1.7;
}
.mono {
  font-family: ui-monospace, SFMono-Regular, Menlo, Consolas, monospace;
  color: #a5f3fc;
}
</style>
