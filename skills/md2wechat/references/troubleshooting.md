# Troubleshooting

## Configuration Issues

**Q: "AppID not configured" error**

Set environment variables or run config init:
```bash
export WECHAT_APPID="your_appid"
export WECHAT_SECRET="your_secret"
# or
bash skill/md2wechat/scripts/run.sh config init
```

**Q: Config file not working**

Check config file location (priority order):
1. `./md2wechat.yaml` (current directory)
2. `~/.md2wechat.yaml`
3. `~/.config/md2wechat/config.yaml`

## Image Issues

**Q: Image upload fails with "invalid filetype"**

WeChat supports JPG, PNG, GIF only:
```bash
# Convert using ImageMagick
convert input.tiff output.jpg
```

**Q: Images not showing in draft**

Images must use WeChat-hosted URLs (`mmbiz.qpic.cn`), not external URLs.

**Q: AI image generation fails**

Check `IMAGE_API_KEY` and `IMAGE_API_BASE` are set correctly.

## WeChat API Issues

**Q: "IP not in whitelist" error**

1. Get your public IP:
```bash
curl ifconfig.me
```

2. Add IP to WeChat whitelist:
   - Visit [微信公众平台](https://mp.weixin.qq.com/)
   - Go to **设置与开发** → **基本配置**
   - Find **IP白名单** section → Click "查看" → Add your IP
   - Wait a few minutes for changes to take effect

**Q: "access_token expired" error**

Token auto-refreshes. If persists:
```bash
bash skill/md2wechat/scripts/run.sh config show
bash skill/md2wechat/scripts/run.sh config init
```

**Q: "content size out of limit" (errcode=45002)**

WeChat limits: < 20,000 characters, < 1 MB total.

Solutions:
1. Shorten article content
2. Reduce inline CSS (use simpler themes)
3. Split into multiple articles

**Q: API rate limit exceeded**

Wait 60 seconds and retry.

## HTML/Style Issues

**Q: Styles not working in WeChat editor**

Check:
1. CSS uses inline `style` attributes (not `<style>` tags)
2. CSS properties are in allowed list
3. No syntax errors (unclosed tags)

**Q: Background color lost in WeChat**

WeChat strips `<body>` styles. Use container div:
```html
<div style="background-color: #faf9f5; padding: 40px 10px;">
  <!-- content -->
</div>
```

**Q: Text color not as expected**

WeChat resets `<p>` color to black. Always specify:
```html
<p style="color: #4a413d;">Text</p>
```

## Command Issues

**Q: "command not found: md2wechat"**

The `run.sh` script auto-downloads the binary. Just use:
```bash
bash skill/md2wechat/scripts/run.sh --help
```

**Q: AI mode very slow**

AI mode takes 10-30 seconds. For faster results, use API mode:
```bash
bash skill/md2wechat/scripts/run.sh convert article.md --mode api
```
