#pragma once
#import <UIKit/UIKit.h>

@interface PouraTasteDotsView : UIControl
@property (nonatomic) NSInteger pouraTasteValue;
- (instancetype)initWithTasteTitle:(NSString *)pouraTasteTitle;
@end
