# NeoTechReborn-LoadFix

解决 Minecraft 1.21.1 上 DivineRPG 和 Supplementaries 并行构造时触发的类初始化死锁。适用于 NeoForge 21.1.268 至 21.1.x，需同时安装这两个模组及其前置。

## 安装

从 [Releases](https://github.com/MOPELotus/NeoTechReborn-LoadFix/releases/latest) 下载 `NeoTechReborn-LoadFix-1.0.0.jar`，放进实例的 mods 目录，重新启动游戏。保留原来的 maxThreads 设置。移除任一目标模组时，也请移除这个 JAR。

## 原理

DivineRPG 1.10.10 注册耙制砂砾方块时，会通过 SupplementariesLoader.rakedGravelEnabled 访问 CommonConfigs$Building。Supplementaries 4.1.4 同时初始化 CommonConfigs 时，也要初始化 Building。若两个线程各自先进入其中一个类，就可能互相等待。

本模组使用 NeoForge 内置的 lowcodefml。全部逻辑都在 [neoforge.mods.toml](src/META-INF/neoforge.mods.toml)。FML 4.0.45 的 ModSorter 根据 BEFORE 和 AFTER 建立依赖图，ModLoader 在并行构造阶段等待前置任务完成，得到以下顺序。

    Supplementaries → NeoTechReborn-LoadFix → DivineRPG

其他无关模组仍能并行构造。没有 Mixin、配置覆盖或新增注册内容。若其他模组强制相反顺序，可能产生排序冲突。此补丁仅针对上述两条初始化路径。

## 构建与验证

使用 JDK 21，在仓库根目录用 PowerShell 运行 `./build.ps1`。也可以执行以下命令。

    jar --create --file NeoTechReborn-LoadFix-1.0.0.jar --date=2026-01-01T00:00:00Z --no-manifest -C src META-INF/neoforge.mods.toml

在独立实例中保持 maxThreads = -1。检查 logs/debug.log 是否发现 divineloadorder，并确认游戏完成模组构造、进入资源加载阶段。若仍停滞，用 `jcmd <PID> Thread.print` 检查有无两个线程分别等待 CommonConfigs 和 CommonConfigs$Building。

## 另一种启动报错

如果崩溃报告中出现 `Mod 'prismpanel' provided a duplicate mod id: zume`，请检查是否同时安装了 PrismPanel 0.0.2、Sodium Options Bridge 1.0 和 Zume 1.2.2。

PrismPanel 和 Sodium Options Bridge 都会向 Sodium 0.8.13 注册 `zume` 设置页。可以在实例副本里停用 Sodium Options Bridge，保留 PrismPanel 和 Zume 后重试。若同时使用 Nolijium，停用该桥接模组也会影响它的设置整合。加载顺序补丁本身不会移除重复的设置页。
