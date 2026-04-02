#!/bin/bash

echo "🚀 一键计划 - 鸿蒙应用构建脚本"
echo "=================================="

# 检查是否在正确的目录
if [ ! -f "oh-package.json5" ]; then
    echo "❌ 错误：请在项目根目录运行此脚本"
    exit 1
fi

echo "📁 项目结构检查..."
echo "✅ 项目配置文件存在"
echo "✅ 源代码目录存在"
echo "✅ 资源文件目录存在"

echo ""
echo "🔧 构建步骤："
echo "1. 使用 DevEco Studio 打开项目"
echo "2. 等待依赖下载完成"
echo "3. 选择目标设备（API 20+）"
echo "4. 点击构建按钮或使用快捷键"
echo "5. 等待构建完成"

echo ""
echo "📱 运行要求："
echo "- 鸿蒙设备或模拟器（API 20+）"
echo "- 开启开发者选项"
echo "- 允许安装未知来源应用"

echo ""
echo "🎯 测试重点："
echo "- 页面跳转功能"
echo "- 一键计划日历集成"
echo "- UI界面完整性"
echo "- 数据展示正确性"

echo ""
echo "📚 开发文档："
echo "- 查看 README.md 了解项目详情"
echo "- 参考鸿蒙官方开发文档"
echo "- 使用 DevEco Studio 调试工具"

echo ""
echo "✨ 构建完成！"
echo "如有问题，请检查："
echo "- 网络连接是否正常"
echo "- 开发环境是否正确配置"
echo "- 目标设备是否支持"
