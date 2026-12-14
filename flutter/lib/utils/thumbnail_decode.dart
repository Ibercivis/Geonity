import 'package:flutter/widgets.dart';

/// Bound decoded display memory, not downloaded bytes or scientific originals.
int thumbnailDecodeWidth(BuildContext context, double logicalWidth) =>
    ((logicalWidth.isFinite ? logicalWidth : MediaQuery.sizeOf(context).width) *
            MediaQuery.devicePixelRatioOf(context))
        .ceil()
        .clamp(1, 2048);
