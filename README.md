# APK Label Extractor

这是一个用于 Android 环境的 Shell 脚本，通过 `aapt2` 工具批量提取第三方应用的包名与应用名称，并将其导出为 JSON 格式

## 主要功能

- 自动识别并提取所有第三方应用的 APK 路径
- 使用 `aapt2` 深入解析 APK 解析应用标签
- 支持指定语言（默认 `zh-CN`）的应用名提取
- 输出标准 CSV（包名与路径对应表）与 JSON（包名与应用名映射表）

## 环境要求

- Android 设备或模拟器（需支持 `pm` 命令）
- Root 环境

## 文件结构

```
.
├── README.md
├── START.sh
├── bin
│   ├── aapt2
│   └── jq
├── dist # 运行后生成
│   ├── ApksLabel.json
│   └── ApksPath.csv
├── lib64
│   └── libaapt2.so
└── sha256sum
```

## 使用方法

- 将脚本及依赖工具完整解压
- 确保脚本具有执行权限：`chmod +x main.sh`
- 运行脚本：`sudo bash START.sh`

## 注意事项

- 脚本会验证同级目录下的 `sha256sum` 文件以确保完整性
- 如果应用未提供您设置的语言标签，脚本将尝试获取默认标签
- 对于无效或无法解析的应用名称，脚本会自动跳过以保证 JSON 格式合法

## 感谢

- aapt2: https://github.com/JonForShort/android-tools/tree/master/build/android-11.0.0_r33/aapt2/arm64-v8a
- jq: https://github.com/jqlang/jq/releases/tag/jq-1.8.1
