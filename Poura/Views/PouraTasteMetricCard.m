#import "PouraTasteMetricCard.h"
#import "PouraTheme.h"

@interface PouraTasteMetricCard ()
@property (nonatomic, strong) UILabel *tasteMetricTitleLabel;
@property (nonatomic, strong) UILabel *tasteMetricValueLabel;
@property (nonatomic, strong) UIView *tasteMetricAccentLine;
@end

@implementation PouraTasteMetricCard

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.translatesAutoresizingMaskIntoConstraints = NO;
        [PouraTheme pouraStyleStoryCard:self];
        _tasteMetricTitleLabel = [PouraTheme pouraLabelWithText:@"" font:[PouraTheme pouraCaptionFont] color:UIColor.secondaryLabelColor];
        _tasteMetricTitleLabel.text = [_tasteMetricTitleLabel.text uppercaseString];
        _tasteMetricValueLabel = [PouraTheme pouraLabelWithText:@"" font:[UIFont systemFontOfSize:25 weight:UIFontWeightBold] color:UIColor.labelColor];
        _tasteMetricAccentLine = [[UIView alloc] init];
        _tasteMetricAccentLine.translatesAutoresizingMaskIntoConstraints = NO;
        _tasteMetricAccentLine.backgroundColor = [PouraTheme pouraCoffeeBrown];
        _tasteMetricAccentLine.layer.cornerRadius = 2;
        [_tasteMetricAccentLine.heightAnchor constraintEqualToConstant:4].active = YES;
        [_tasteMetricAccentLine.widthAnchor constraintEqualToConstant:36].active = YES;
        UIStackView *stack = [[UIStackView alloc] initWithArrangedSubviews:@[_tasteMetricAccentLine, _tasteMetricTitleLabel, _tasteMetricValueLabel]];
        stack.translatesAutoresizingMaskIntoConstraints = NO;
        stack.axis = UILayoutConstraintAxisVertical;
        stack.spacing = 10;
        [self addSubview:stack];
        [NSLayoutConstraint activateConstraints:@[
            [stack.topAnchor constraintEqualToAnchor:self.topAnchor constant:16],
            [stack.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:16],
            [stack.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-16],
            [stack.bottomAnchor constraintEqualToAnchor:self.bottomAnchor constant:-16]
        ]];
    }
    return self;
}

- (void)shapeMetricWithTitle:(NSString *)pouraMetricTitle pouraMetricValue:(NSString *)pouraMetricValue {
    self.tasteMetricTitleLabel.text = [pouraMetricTitle uppercaseString];
    self.tasteMetricValueLabel.text = pouraMetricValue.length ? pouraMetricValue : @"-";
}

@end
