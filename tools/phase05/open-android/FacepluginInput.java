package com.omnexa.oneflock.phase05android;

import java.nio.ByteBuffer;

/** Half-pixel bilinear resize of normalized RGB pixels, matching the reference input order. */
final class FacepluginInput {
    static final int EDGE = 224;

    private FacepluginInput() {}

    static void write(int[] pixels, int width, int height, ByteBuffer input) {
        for (int y = 0; y < EDGE; y++) {
            float sourceY = (float) ((y + 0.5) * height / EDGE - 0.5);
            int top = Math.max(0, (int) Math.floor(sourceY));
            int bottom = Math.min(height - 1, top + 1);
            float fy = Math.max(0f, sourceY - top);
            for (int x = 0; x < EDGE; x++) {
                float sourceX = (float) ((x + 0.5) * width / EDGE - 0.5);
                int left = Math.max(0, (int) Math.floor(sourceX));
                int right = Math.min(width - 1, left + 1);
                float fx = Math.max(0f, sourceX - left);
                int topLeft = pixels[top * width + left];
                int topRight = pixels[top * width + right];
                int bottomLeft = pixels[bottom * width + left];
                int bottomRight = pixels[bottom * width + right];
                for (int shift = 16; shift >= 0; shift -= 8) {
                    float upper = channel(topLeft, shift) * (1 - fx) + channel(topRight, shift) * fx;
                    float lower = channel(bottomLeft, shift) * (1 - fx) + channel(bottomRight, shift) * fx;
                    input.putFloat(upper * (1 - fy) + lower * fy);
                }
            }
        }
    }

    private static float channel(int pixel, int shift) {
        return ((pixel >> shift) & 255) / 255f;
    }
}
