# 在 Terminal 调用 Mathematica（按网页方法整理）

参考网页：<https://suzuki-r.github.io/link/MathKernelTips.html>

## 1) 准备 kernel 命令
网页建议在 macOS 配置别名：

```bash
alias math="/Applications/Mathematica.app/Contents/MacOS/MathKernel"
```

如果你用 zsh，请加到 `~/.zshrc` 后执行 `source ~/.zshrc`。

本目录也提供了 `run_math.sh`，会自动尝试：
- `math`
- `MathKernel`
- `WolframKernel`
- `/Applications/Mathematica.app/Contents/MacOS/MathKernel`
- `/Applications/Mathematica.app/Contents/MacOS/WolframKernel`

## 2) Batch mode（网页中的 `< test.m > out.txt`）

```bash
./run_math.sh batch batch_test.m out.txt
```

等价于网页里的：

```bash
math -noprompt < test.m > out.txt
```

说明：
- `batch_test.m` 里有 `AppendTo[$Echo, "stdout"]`，会把输入行回显到输出文件。
- 末尾用 `Exit[]` 让 kernel 计算结束后自动退出。

## 3) Script mode（网页中的 `math -script test.m`）

```bash
./run_math.sh script script_test.m
```

说明：
- script 模式默认不自动打印结果。
- `script_test.m` 使用 `OpenWrite`/`WriteString` 把结果写到 `script_output.txt`。

## 4) 直接进入 kernel 交互

```bash
./run_math.sh shell
```

## 5) 常见问题
- 找不到内核：
  - 先试 `command -v WolframKernel` 或 `command -v MathKernel`
  - 或手动指定：

```bash
MATH_CMD="/Applications/Mathematica.app/Contents/MacOS/WolframKernel" ./run_math.sh script script_test.m
```
