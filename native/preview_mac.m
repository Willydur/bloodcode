#import <AppKit/AppKit.h>
#import <ImageIO/ImageIO.h>
#import <QuickLookThumbnailing/QuickLookThumbnailing.h>
#include "preview.h"

static NSURL *url_of(const uint8_t *path, size_t len) {
    NSString *s = [[NSString alloc] initWithBytes:path length:len encoding:NSUTF8StringEncoding];
    return s ? [NSURL fileURLWithPath:s isDirectory:NO] : nil;
}

static bool is_svg(NSURL *url) { return [url.pathExtension.lowercaseString isEqualToString:@"svg"]; }

// The page as readers see it: its crop box, turned by its rotation.
static CGSize page_size(CGPDFPageRef page) {
    CGSize s = CGPDFPageGetBoxRect(page, kCGPDFCropBox).size;
    int turn = ((CGPDFPageGetRotationAngle(page) % 360) + 360) % 360;
    return turn == 90 || turn == 270 ? CGSizeMake(s.height, s.width) : s;
}

// What Quick Look shows for documents, films and the like. NULL when it has only an icon to offer.
static CGImageRef thumbnail(NSURL *url, CGFloat side) {
    QLThumbnailGenerationRequest *ask = [[QLThumbnailGenerationRequest alloc] initWithFileAtURL:url size:CGSizeMake(side, side) scale:1
        representationTypes:QLThumbnailGenerationRequestRepresentationTypeThumbnail];
    dispatch_semaphore_t done = dispatch_semaphore_create(0);
    __block CGImageRef found = NULL;
    [QLThumbnailGenerator.sharedGenerator generateBestRepresentationForRequest:ask completionHandler:^(QLThumbnailRepresentation *r, NSError *e) {
        (void)e;
        if (r && r.type == QLThumbnailRepresentationTypeThumbnail) found = CGImageRetain(r.CGImage);
        dispatch_semaphore_signal(done);
    }];
    if (dispatch_semaphore_wait(done, dispatch_time(DISPATCH_TIME_NOW, 8 * (int64_t)NSEC_PER_SEC)) != 0) {
        [QLThumbnailGenerator.sharedGenerator cancelRequest:ask];
        // The handler still runs once after a cancel, and owns `found` until then.
        dispatch_semaphore_wait(done, dispatch_time(DISPATCH_TIME_NOW, (int64_t)NSEC_PER_SEC));
    }
    return found;
}

static void put(float *sizes, size_t len, size_t page, CGSize s) {
    if (page * 2 + 1 < len) { sizes[page * 2] = (float)s.width; sizes[page * 2 + 1] = (float)s.height; }
}

int32_t bloodcode_preview_inspect(const uint8_t *path, size_t path_len, float *sizes, size_t sizes_len, uint32_t *count) {
    @autoreleasepool {
        *count = 0;
        NSURL *url = url_of(path, path_len);
        if (!url) return PREVIEW_NONE;
        if (is_svg(url)) {
            NSImage *im = [[NSImage alloc] initWithContentsOfURL:url];
            if (!im || im.size.width < 1 || im.size.height < 1) return PREVIEW_NONE;
            put(sizes, sizes_len, 0, im.size);
            *count = 1;
            return PREVIEW_VECTOR;
        }
        CGPDFDocumentRef pdf = [url.pathExtension.lowercaseString isEqualToString:@"pdf"] ? CGPDFDocumentCreateWithURL((__bridge CFURLRef)url) : NULL;
        if (pdf) {
            size_t n = CGPDFDocumentIsUnlocked(pdf) ? CGPDFDocumentGetNumberOfPages(pdf) : 0;
            for (size_t i = 0; i < n && i * 2 + 1 < sizes_len; i++) {
                CGPDFPageRef page = CGPDFDocumentGetPage(pdf, i + 1);
                put(sizes, sizes_len, i, page ? page_size(page) : CGSizeMake(612, 792));
            }
            CGPDFDocumentRelease(pdf);
            *count = (uint32_t)n;
            return n > 0 ? PREVIEW_PDF : PREVIEW_NONE;
        }
        CGImageSourceRef src = CGImageSourceCreateWithURL((__bridge CFURLRef)url, NULL);
        if (src) {
            // Icon files hold several sizes; the main one is the one worth showing.
            size_t at = CGImageSourceGetPrimaryImageIndex(src);
            NSDictionary *p = CFBridgingRelease(CGImageSourceCopyPropertiesAtIndex(src, at, NULL));
            CFRelease(src);
            double w = [p[(id)kCGImagePropertyPixelWidth] doubleValue], h = [p[(id)kCGImagePropertyPixelHeight] doubleValue];
            if (w >= 1 && h >= 1) {
                // Orientations 5 to 8 are photos lying on their side.
                bool turned = [p[(id)kCGImagePropertyOrientation] intValue] >= 5;
                put(sizes, sizes_len, 0, turned ? CGSizeMake(h, w) : CGSizeMake(w, h));
                *count = 1;
                return PREVIEW_IMAGE;
            }
        }
        CGImageRef im = thumbnail(url, 1024);
        if (!im) return PREVIEW_NONE;
        put(sizes, sizes_len, 0, CGSizeMake(CGImageGetWidth(im), CGImageGetHeight(im)));
        CGImageRelease(im);
        *count = 1;
        return PREVIEW_THUMBNAIL;
    }
}

// Two greys behind transparent pictures, so black drawings and white ones both show.
static void checker(CGContextRef g, uint32_t w, uint32_t h) {
    const uint32_t cell = 16;
    CGContextSetRGBFillColor(g, 0.40, 0.40, 0.40, 1);
    CGContextFillRect(g, CGRectMake(0, 0, w, h));
    CGContextSetRGBFillColor(g, 0.34, 0.34, 0.34, 1);
    for (uint32_t y = 0; y < h; y += cell) for (uint32_t x = (y / cell % 2) * cell; x < w; x += cell * 2) CGContextFillRect(g, CGRectMake(x, y, cell, cell));
}

int32_t bloodcode_preview_render(const uint8_t *path, size_t path_len, int32_t kind, uint32_t page, uint32_t w, uint32_t h, uint8_t *rgba, size_t rgba_len) {
    if (w == 0 || h == 0 || rgba_len != (size_t)w * h * 4) return 0;
    @autoreleasepool {
        NSURL *url = url_of(path, path_len);
        if (!url) return 0;
        CGColorSpaceRef cs = CGColorSpaceCreateWithName(kCGColorSpaceSRGB);
        CGContextRef g = CGBitmapContextCreate(rgba, w, h, 8, (size_t)w * 4, cs, (CGBitmapInfo)kCGImageAlphaPremultipliedLast | (CGBitmapInfo)kCGBitmapByteOrder32Big);
        CGColorSpaceRelease(cs);
        if (!g) return 0;
        CGContextSetInterpolationQuality(g, kCGInterpolationHigh);
        CGRect all = CGRectMake(0, 0, w, h);
        int32_t drawn = 0;
        if (kind == PREVIEW_PDF) {
            CGPDFDocumentRef pdf = CGPDFDocumentCreateWithURL((__bridge CFURLRef)url);
            CGPDFPageRef p = pdf ? CGPDFDocumentGetPage(pdf, page + 1) : NULL;
            if (p) {
                CGContextSetRGBFillColor(g, 1, 1, 1, 1);
                CGContextFillRect(g, all);
                CGSize s = page_size(p);
                if (s.width > 0 && s.height > 0) {
                    CGContextScaleCTM(g, w / s.width, h / s.height);
                    CGContextConcatCTM(g, CGPDFPageGetDrawingTransform(p, kCGPDFCropBox, CGRectMake(0, 0, s.width, s.height), 0, true));
                    CGContextDrawPDFPage(g, p);
                    drawn = 1;
                }
            }
            CGPDFDocumentRelease(pdf);
        } else if (kind == PREVIEW_VECTOR) {
            NSImage *im = [[NSImage alloc] initWithContentsOfURL:url];
            if (im) {
                checker(g, w, h);
                [NSGraphicsContext saveGraphicsState];
                NSGraphicsContext.currentContext = [NSGraphicsContext graphicsContextWithCGContext:g flipped:NO];
                [im drawInRect:all fromRect:NSZeroRect operation:NSCompositingOperationSourceOver fraction:1];
                [NSGraphicsContext restoreGraphicsState];
                drawn = 1;
            }
        } else {
            CGImageRef im = NULL;
            if (kind == PREVIEW_IMAGE) {
                CGImageSourceRef src = CGImageSourceCreateWithURL((__bridge CFURLRef)url, NULL);
                if (src) {
                    // Reads no more of a huge photo than is shown, and turns it the right way up.
                    NSDictionary *o = @{ (id)kCGImageSourceCreateThumbnailFromImageAlways: @YES, (id)kCGImageSourceCreateThumbnailWithTransform: @YES,
                                         (id)kCGImageSourceThumbnailMaxPixelSize: @(MAX(w, h)), (id)kCGImageSourceShouldCacheImmediately: @YES };
                    im = CGImageSourceCreateThumbnailAtIndex(src, CGImageSourceGetPrimaryImageIndex(src), (__bridge CFDictionaryRef)o);
                    CFRelease(src);
                }
            } else {
                im = thumbnail(url, MAX(w, h));
            }
            if (im) {
                CGImageAlphaInfo a = CGImageGetAlphaInfo(im);
                if (a != kCGImageAlphaNone && a != kCGImageAlphaNoneSkipFirst && a != kCGImageAlphaNoneSkipLast) checker(g, w, h);
                CGContextDrawImage(g, all, im);
                CGImageRelease(im);
                drawn = 1;
            }
        }
        CGContextRelease(g);
        return drawn;
    }
}
