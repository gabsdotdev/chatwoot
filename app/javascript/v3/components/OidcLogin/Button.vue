<script setup>
import { ref, onMounted, nextTick } from 'vue';
import Icon from 'dashboard/components-next/icon/Icon.vue';

const props = defineProps({
  autoSubmit: { type: Boolean, default: false },
});

const csrfToken = ref('');
const form = ref(null);

onMounted(async () => {
  csrfToken.value =
    document
      .querySelector('meta[name="csrf-token"]')
      ?.getAttribute('content') || '';

  if (props.autoSubmit) {
    // The sign in request must be a POST carrying the CSRF token, so wait for it to render.
    await nextTick();
    form.value.submit();
  }
});
</script>

<template>
  <form
    ref="form"
    class="flex flex-col"
    method="POST"
    action="/omniauth/openid_connect"
  >
    <input type="hidden" name="authenticity_token" :value="csrfToken" />
    <button
      type="submit"
      class="inline-flex justify-center w-full px-4 py-3 bg-n-background dark:bg-n-solid-3 items-center rounded-md shadow-sm ring-1 ring-inset ring-n-container dark:ring-n-container focus:outline-offset-0 hover:bg-n-alpha-2 dark:hover:bg-n-alpha-2"
    >
      <Icon icon="i-lucide-key-round" class="size-5 text-n-slate-11" />
      <span class="ms-2 text-base font-medium text-n-slate-12">
        {{ $t('LOGIN.OAUTH.OIDC_LOGIN') }}
      </span>
    </button>
  </form>
</template>
