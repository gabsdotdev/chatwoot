import { shallowMount, flushPromises } from '@vue/test-utils';
import OidcLoginButton from './Button.vue';

describe('OidcLoginButton.vue', () => {
  beforeEach(() => {
    const meta = document.createElement('meta');
    meta.setAttribute('name', 'csrf-token');
    meta.setAttribute('content', 'csrf-token-value');
    document.head.appendChild(meta);
  });

  afterEach(() => {
    document.head.querySelector('meta[name="csrf-token"]')?.remove();
  });

  it('posts to the OpenID Connect sign in request path with the CSRF token', async () => {
    const wrapper = shallowMount(OidcLoginButton, {
      mocks: { $t: text => text },
    });
    await wrapper.vm.$nextTick();
    const form = wrapper.find('form');

    expect(form.attributes('method')).toBe('POST');
    expect(form.attributes('action')).toBe('/omniauth/openid_connect');
    expect(wrapper.find('input[name="authenticity_token"]').element.value).toBe(
      'csrf-token-value'
    );
    expect(wrapper.find('button[type="submit"]').exists()).toBe(true);
  });

  it('submits the form with the CSRF token on mount when auto submit is on', async () => {
    let submittedToken;
    const submit = vi
      .spyOn(HTMLFormElement.prototype, 'submit')
      .mockImplementation(function captureToken() {
        submittedToken = this.querySelector(
          'input[name="authenticity_token"]'
        ).value;
      });

    shallowMount(OidcLoginButton, {
      props: { autoSubmit: true },
      mocks: { $t: text => text },
    });
    await flushPromises();

    expect(submit).toHaveBeenCalledTimes(1);
    expect(submittedToken).toBe('csrf-token-value');
    submit.mockRestore();
  });

  it('does not submit on mount by default', async () => {
    const submit = vi
      .spyOn(HTMLFormElement.prototype, 'submit')
      .mockImplementation(() => {});

    shallowMount(OidcLoginButton, { mocks: { $t: text => text } });
    await flushPromises();

    expect(submit).not.toHaveBeenCalled();
    submit.mockRestore();
  });
});
