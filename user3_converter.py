"""MHST3 的 .user.3 导出兼容处理。"""

import math
from typing import Any

from pyreuser3 import User3Exporter


class MHST3Exporter(User3Exporter):
    """沿用上游的递归和舍入规则，将非有限浮点数写成 JSON 字符串。"""

    def _round_export_floats(self, value: Any) -> Any:
        if isinstance(value, float) and not math.isfinite(value):
            if math.isnan(value):
                return "NaN"
            return "Infinity" if value > 0 else "-Infinity"
        return super()._round_export_floats(value=value)
