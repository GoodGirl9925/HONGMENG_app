import { Shape, Path } from '@ohos/graphics';

// 定义一个带圆角的梯形形状
const RoundedTrapezoid = () => {
  const path = new Path();
  
  // 设置梯形的关键参数
  const topWidth = 120;       // 上底宽度
  const bottomWidth = 160;    // 下底宽度
  const height = 80;          // 高度
  const cornerRadius = 15;    // 圆角半径
  
  // 移动到左下角起点
  path.moveTo(0, height);
  
  // 底部直线（左下 -> 右下）
  path.lineTo(bottomWidth, height);

  // 添加右下角圆弧
  path.arcTo(new Rect({
    left: bottomWidth - cornerRadius,
    top: height - cornerRadius,
    right: bottomWidth,
    bottom: height
  }), Math.PI / 2, Math.PI / 2, false);

  // 连接到右上顶点
  path.lineTo(topWidth + cornerRadius, 0);

  // 添加右上角圆弧
  path.arcTo(new Rect({
    left: topWidth,
    top: 0,
    right: topWidth + cornerRadius * 2,
    bottom: cornerRadius * 2
  }), 0, Math.PI / 2, false);

  // 连接到左上顶点
  path.lineTo(cornerRadius, 0);

  // 添加左上角圆弧
  path.arcTo(new Rect({
    left: 0,
    top: 0,
    right: cornerRadius * 2,
    bottom: cornerRadius * 2
  }), 3 * Math.PI / 2, Math.PI / 2, false);

  // 返回到左下角闭合路径
  path.close();

  return path;
};