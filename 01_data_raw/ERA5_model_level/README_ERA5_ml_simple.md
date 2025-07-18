# ERA5 Model Level Simple Downloader

## 概述
基于成功的 `ERA5-pl_proxy.py` 模式开发的简单、可靠的ERA5模式层数据下载工具。

## 文件说明

### ERA5-ml_simple.py
- **用途**: 下载单个参数的ERA5模式层数据
- **特点**: 
  - 基于验证成功的pressure level下载模式
  - 支持所有137个模式层
  - 包含文件大小完整性检查
  - 自动处理地面位势(仅1层)和其他变量(137层)

### era5_simple_test.sh
- **用途**: SLURM批处理作业测试脚本
- **功能**:
  - 自动化下载和验证
  - 文件完整性检查
  - 使用h5netcdf验证数据可读性

## 参数代码
- `129`: 地面位势 (仅1层)
- `130`: 温度 (137层)
- `131`: U风分量 (137层)
- `132`: V风分量 (137层)
- `133`: 比湿 (137层)

## 使用方法

### 单次下载
```bash
python ERA5-ml_simple.py YYYYMMDDHH output.nc 0.25 PARAM_CODE http_proxy https_proxy
```

示例:
```bash
python ERA5-ml_simple.py 2018091300 temperature.nc 0.25 130 http://192.168.134.192:8080 http://192.168.134.192:8080
```

### 批处理作业
```bash
sbatch era5_simple_test.sh
```

## 验证结果
- ✅ 温度数据 (参数130): 成功下载137层
- ✅ 文件大小: 190MB (压缩优化)
- ✅ 数据维度: (1, 137, 721, 1440)
- ✅ 可用h5netcdf引擎读取
- ✅ 模式层次: 1.0 到 137.0

## 下一步
可基于此脚本扩展到48小时多变量批量下载。
