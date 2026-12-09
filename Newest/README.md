# Heepo Welcome

`index.html` 是完整、可离线运行的欢迎页。部署时只需上传这一个文件；CSS、JavaScript、原有 Logo 和 SVG 插画均已内嵌，没有字体、图片、框架或 CDN 请求。

页面品牌名称已更新为 Heepo。消息桥 `PouraStart`、消息来源 `PouraBegin` 以及已有 JavaScript 接口名称沿用原约定，保证宿主接入兼容。

## 预览与部署

直接用浏览器打开 `index.html`，或将其作为静态网站首页上传至自己的 HTTPS 服务。普通浏览器中点击 Continue 会显示短暂等待反馈，然后恢复按钮，不跳转到占位页面。

需要本机 HTTP 预览时，在项目根目录执行：

```sh
python3 -m http.server 8765 --bind 127.0.0.1 --directory Newest
```

随后打开 `http://127.0.0.1:8765/`。上传时无需包含本说明和预览截图。

## 视觉依据

- 主题依据 `Poura/Utils/PouraTheme.m`：咖啡棕 `#7a5238`、奶油色背景、系统字体、16px 按钮圆角和轻柔阴影。
- Logo 来自 `Poura/Assets.xcassets/Poura.imageset/logo.png`，缩小后以 PNG 数据内嵌，保留原有橙色图形。
- 主标题沿用 App 的 “Brew your own taste.”，插画围绕手冲、咖啡豆和分享壶展开；没有虚构记录、评分或用户数据。
- 本次新增文件全部位于 `Newest`，未修改已有原生代码、工程配置或入口。当前检出的项目没有登录注册首页、WebView 容器或 `PouraStart` 宿主实现，因此尚未完成真实登录导航，也无法核对登录注册页的视觉。

## App 消息约定

Continue 有同步点击锁、按下反馈和等待状态。存在消息桥时，只发送一次以下消息：

```js
window.webkit.messageHandlers.PouraStart.postMessage({
  action: "Ok",
  source: "PouraBegin"
});
```

发送成功后保持等待，不用定时器恢复点击，避免宿主处理较慢时重复导航。宿主若取消导航或导航失败，可在当前页面执行 `window.PouraWelcome.reset()`。桥调用同步抛出异常时，页面会自动恢复按钮并通过辅助技术播报错误。

后续接入应优先复用 App 实际使用的 WKWebView 容器和消息处理器：

1. 加载前注册 `PouraStart`，WebView 及其背景色使用 `#fbf7f1`，将容器铺满窗口，让网页通过 `viewport-fit=cover` 和安全区域自行安排内容，避免重复留白。
2. 在宿主核对消息来自受信任的 Welcome 主框架，且 `action` 严格为 `Ok`、`source` 严格为 `PouraBegin`；宿主也应防止重复处理。
3. 有效消息只进入新的登录注册首页。不要将其连接至旧 A 面欢迎页、旧登录控制器或现有 Tab 首页。当前仓库没有该新首页的实现，不能用猜测的类名或 URL 替代。
4. WKWebView 的 `scrollView.scrollEnabled`、`bounces` 和自动 inset 调整只在 Welcome 显示期间按需配置；离开时恢复原配置。不要通过全局 `WKUserScript` 向登录注册表单和普通 B 页面注入这里的手势限制。
5. 后续接入 Loading 时仅使用现有按钮等待状态，保留已确认的 Logo、插画、文案与布局。

网页已经处理固定视口、禁止滚动、双击、多指缩放、长按选择、图片拖拽和上下文菜单；原生 WKWebView 自身的回弹和容器边缘表现仍需接入时在实际宿主验证。

## 独立网页连接登录

浏览器没有原生消息桥时，页面发送可取消的 `poura:begin` 事件。后续将真实的新登录首页地址填入部署版本的监听器即可；App 中优先使用原生消息桥，不发送该网页事件。

```js
window.addEventListener("poura:begin", function (event) {
  // 阻止预览状态自动恢复，并由网站接管真实导航。
  event.preventDefault();
  window.location.assign("/account");
});
```

`/account` 只是集成说明中的地址示意，欢迎页没有内置此跳转或创建占位登录页面。应替换为部署环境已经存在的新登录注册首页；导航失败时调用 `window.PouraWelcome.reset()`。

## 验证范围

已通过 12 组布局检查：320×480、320×568、375×667、393×852、414×896、430×932、568×320、667×375、812×375、844×390、1024×768、1440×900。文字、插画、按钮及底部说明均位于视口内，没有页面溢出或主要区域重叠。

已通过顶部 59px、底部 34px 的竖屏安全区，以及左右各 44px、底部 21px 的横屏安全区模拟检查。另已检查按钮真实触摸、重复点击、精确消息内容、手势拦截、独立浏览器等待恢复、键盘操作、桥接异常恢复、网页导航事件接管，以及断网时通过本地文件加载与点击；未发现脚本错误或外部资源请求。

预览截图保存在 `previews/`，实际交付网页仍只需要 `index.html`。

自动布局验证使用本机 Chrome。iOS WKWebView 宿主导航、原生回弹与真实设备边缘效果尚待后续接入验证。
