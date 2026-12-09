#import "PouraTasteDotsView.h"
#import "PouraTheme.h"

@interface PouraTasteDotsView ()
@property (nonatomic, strong) UILabel *tasteDotTitleLabel;
@property (nonatomic, strong) UIStackView *tasteDotStack;
@property (nonatomic, strong) NSMutableArray<UIButton *> *tasteDotButtons;
@end

@implementation PouraTasteDotsView

- (instancetype)initWithTasteTitle:(NSString *)pouraTasteTitle {
    self = [super initWithFrame:CGRectZero];
    if (self) {
        self.translatesAutoresizingMaskIntoConstraints = NO;
        _pouraTasteValue = 0;
        _tasteDotButtons = [NSMutableArray array];
        _tasteDotTitleLabel = [PouraTheme pouraLabelWithText:pouraTasteTitle font:[PouraTheme pouraCaptionFont] color:UIColor.secondaryLabelColor];
        _tasteDotStack = [[UIStackView alloc] init];
        _tasteDotStack.translatesAutoresizingMaskIntoConstraints = NO;
        _tasteDotStack.axis = UILayoutConstraintAxisHorizontal;
        _tasteDotStack.spacing = 8;
        _tasteDotStack.alignment = UIStackViewAlignmentCenter;
        [self addSubview:_tasteDotTitleLabel];
        [self addSubview:_tasteDotStack];
        for (NSInteger i = 1; i <= 5; i++) {
            UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
            button.tag = i;
            UIImageSymbolConfiguration *config = [UIImageSymbolConfiguration configurationWithPointSize:24 weight:UIImageSymbolWeightSemibold];
            [button setImage:[[UIImage systemImageNamed:@"star.fill"] imageWithConfiguration:config] forState:UIControlStateNormal];
            [button addTarget:self action:@selector(pouraTapTasteDot:) forControlEvents:UIControlEventTouchUpInside];
            button.contentEdgeInsets = UIEdgeInsetsMake(5, 5, 5, 5);
            [button.widthAnchor constraintEqualToConstant:38].active = YES;
            [button.heightAnchor constraintEqualToConstant:38].active = YES;
            [_tasteDotButtons addObject:button];
            [_tasteDotStack addArrangedSubview:button];
        }
        [NSLayoutConstraint activateConstraints:@[
            [_tasteDotTitleLabel.topAnchor constraintEqualToAnchor:self.topAnchor],
            [_tasteDotTitleLabel.leadingAnchor constraintEqualToAnchor:self.leadingAnchor],
            [_tasteDotTitleLabel.trailingAnchor constraintEqualToAnchor:self.trailingAnchor],
            [_tasteDotStack.topAnchor constraintEqualToAnchor:_tasteDotTitleLabel.bottomAnchor constant:4],
            [_tasteDotStack.leadingAnchor constraintEqualToAnchor:self.leadingAnchor],
            [_tasteDotStack.trailingAnchor constraintLessThanOrEqualToAnchor:self.trailingAnchor],
            [_tasteDotStack.bottomAnchor constraintEqualToAnchor:self.bottomAnchor]
        ]];
        [self refreshPouraTasteDots];
    }
    return self;
}

- (void)setPouraTasteValue:(NSInteger)pouraTasteValue {
    _pouraTasteValue = MAX(0, MIN(5, pouraTasteValue));
    [self refreshPouraTasteDots];
}

- (void)pouraTapTasteDot:(UIButton *)pouraTasteButton {
    self.pouraTasteValue = pouraTasteButton.tag;
    [self sendActionsForControlEvents:UIControlEventValueChanged];
}

- (CGSize)intrinsicContentSize {
    return CGSizeMake(222, 60);
}

- (void)refreshPouraTasteDots {
    for (UIButton *pouraTasteButton in self.tasteDotButtons) {
        UIColor *pouraTasteColor = pouraTasteButton.tag <= self.pouraTasteValue ? [PouraTheme pouraCoffeeBrown] : UIColor.tertiaryLabelColor;
        pouraTasteButton.tintColor = pouraTasteColor;
    }
}

@end
