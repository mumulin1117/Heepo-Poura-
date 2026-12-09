#import "pourRhythmSketch.h"
#import "cuppingTable.h"
#import "beanArchive.h"
#import "PouraScreens.h"
#import "PouraConstants.h"
#import "PouraBeanCellar.h"
#import "PouraBrewJournal.h"
#import "PouraCupValueBank.h"
#import "PouraBrewCreditShelf.h"
#import "PouraGroundsVault.h"
#import "PouraTheme.h"
#import "PouraBrewClock.h"
#import "PouraCraftFormKit.h"
#import "PouraBeanShelfCell.h"
#import "PouraTuneTrailCell.h"
#import "PouraTasteDotsView.h"
#import "PouraTasteMetricCard.h"
#import <UserNotifications/UserNotifications.h>

static NSString * const PouraBeanShelfReuseCup = @"PouraBeanShelfReuseCup";
static NSString * const PouraTuneTrailReuseCup = @"PouraTuneTrailReuseCup";
static NSInteger const PouraBeanRoastChoiceValueTag = 7101;
static NSInteger const PouraBrewStageChoiceValueTag = 7201;
static NSInteger const PouraIdealCupGuideCost = 50;
static NSString * const PouraIdealCupPourBreak = @"\n\n<POURA_IDEAL_CUP_POUR_BREAK>\n\n";

static NSString *PouraCupText(NSString *pouraText) { return pouraText.length ? pouraText : @"-"; }
static NSNumber *PouraTasteScore(NSInteger pouraScore) { return @(MAX(0, MIN(5, pouraScore))); }
static NSString *PouraIdealCupSuggestionKey(BrewTry *pouraBrew) {
    return [NSString stringWithFormat:@"poura_ideal_cup_path_%@", pouraBrew.brewId ?: @"fresh_brew"];
}

static NSString *PouraIdealCupToneRead(BrewTry *pouraBrew) {
    NSInteger bitterness = pouraBrew.bitterness.integerValue;
    NSInteger acidity = pouraBrew.acidity.integerValue;
    NSInteger sweetness = pouraBrew.sweetness.integerValue;
    NSInteger body = pouraBrew.body.integerValue;
    if (bitterness >= 4) {
        return @"bitterness is carrying the finish, so the next cup should protect sweetness before adding more extraction";
    }
    if (acidity >= 4 && sweetness <= 3) {
        return @"acidity is arriving before sweetness, which usually means the cup needs a gentler path toward extraction";
    }
    if (body <= 2) {
        return @"the cup reads light in body, so a small move toward more contact should help it feel rounder";
    }
    if (sweetness >= 4 && bitterness <= 3) {
        return @"sweetness is already in a good place, so the next cup should be a controlled repeat rather than a reset";
    }
    return @"the cup is close enough to tune carefully, and the best next move is one small variable change";
}

static NSString *PouraIdealCupRecipeRead(BrewTry *pouraBrew) {
    NSMutableArray<NSString *> *pouraParts = [NSMutableArray array];
    if (pouraBrew.method.length) { [pouraParts addObject:pouraBrew.method]; }
    if (pouraBrew.coffeeDose.doubleValue > 0 && pouraBrew.waterAmount.doubleValue > 0) {
        [pouraParts addObject:[NSString stringWithFormat:@"%.1fg coffee to %.0fg water", pouraBrew.coffeeDose.doubleValue, pouraBrew.waterAmount.doubleValue]];
    } else if (pouraBrew.ratio.doubleValue > 0) {
        [pouraParts addObject:[NSString stringWithFormat:@"1:%.1f ratio", pouraBrew.ratio.doubleValue]];
    }
    if (pouraBrew.waterTemperature.integerValue > 0) {
        [pouraParts addObject:[NSString stringWithFormat:@"%ldC water", (long)pouraBrew.waterTemperature.integerValue]];
    }
    if (pouraBrew.brewTimeSeconds.integerValue > 0) {
        [pouraParts addObject:[NSString stringWithFormat:@"%lds drawdown", (long)pouraBrew.brewTimeSeconds.integerValue]];
    }
    return pouraParts.count ? [pouraParts componentsJoinedByString:@", "] : @"this recipe";
}

static NSString *PouraIdealCupPackSuggestion(NSArray<NSArray<NSString *> *> *pouraMarks) {
    NSMutableArray<NSString *> *pouraPackedMarks = [NSMutableArray array];
    for (NSArray<NSString *> *pouraMark in pouraMarks) {
        if (pouraMark.count < 2) { continue; }
        [pouraPackedMarks addObject:[NSString stringWithFormat:@"%@\n%@", pouraMark[0], pouraMark[1]]];
    }
    return [pouraPackedMarks componentsJoinedByString:PouraIdealCupPourBreak];
}

static NSString *PouraIdealCupFreshSuggestion(BrewTry *pouraBrew) {
    NSString *pouraRecipeRead = PouraIdealCupRecipeRead(pouraBrew);
    NSString *pouraToneRead = PouraIdealCupToneRead(pouraBrew);
    NSString *pouraBeanName = PouraCupText(pouraBrew.beanName);
    NSArray<NSArray<NSArray<NSString *> *> *> *pouraCoachDrafts = @[
        @[
            @[@"Cup Read", [NSString stringWithFormat:@"%@ shows a clear baseline: %@. The taste pattern says %@, so this is a cup to tune carefully rather than rebuild from zero.", pouraBeanName, pouraRecipeRead, pouraToneRead]],
            @[@"Next Brew", @"Keep dose and water unchanged. Move the grind one small notch finer if the cup felt thin or sour, or one small notch coarser if the finish felt dry. Do not change temperature at the same time."],
            @[@"Watch For", @"Compare sweetness first, then clarity, then finish. If sweetness improves without added dryness, keep this direction for one more brew before changing another variable."]
        ],
        @[
            @[@"Cup Read", [NSString stringWithFormat:@"%@ gives you enough structure to compare the next brew clearly. The current profile suggests %@.", pouraRecipeRead, pouraToneRead]],
            @[@"Next Brew", @"Repeat the recipe with a calmer pour through the first half of the brew. If drawdown rushes, tighten the grind slightly; if it stalls or tastes woody, loosen it slightly."],
            @[@"Watch For", @"A better cup should feel sweeter in the middle, cleaner at the edge, and less noisy in the aftertaste. If only intensity changes, the adjustment was probably too large."]
        ],
        @[
            @[@"Cup Read", [NSString stringWithFormat:@"This recipe is useful as a control point: %@. Because %@, the next move should isolate grind before touching ratio or temperature.", pouraRecipeRead, pouraToneRead]],
            @[@"Next Brew", @"Hold brewer, dose, water, and pour pattern steady. Change grind by the smallest usable increment, then taste the cup at warm and lukewarm temperatures before judging it."],
            @[@"Watch For", @"If the cup becomes sharper or heavier, return to this grind and adjust water temperature by 1-2C instead. Small changes will give you a cleaner signal."]
        ],
        @[
            @[@"Cup Read", [NSString stringWithFormat:@"%@ does not need a dramatic reset. The important read is that %@.", pouraBeanName, pouraToneRead]],
            @[@"Next Brew", @"Aim for balance rather than intensity. Keep the ratio stable, pour evenly, and let contact time do the tuning: slightly longer for more body, slightly shorter for less bitterness."],
            @[@"Watch For", @"The ideal direction should make the cup feel more coherent, not simply stronger. Look for a smoother finish and a clearer link between aroma and sweetness."]
        ],
        @[
            @[@"Cup Read", [NSString stringWithFormat:@"%@ is the right place to work from. With %@, the safest next test is a single-variable adjustment.", pouraRecipeRead, pouraToneRead]],
            @[@"Next Brew", @"Keep the same bean dose and total water. Adjust grind by one step and keep the pour pattern as close as possible to this brew."],
            @[@"Watch For", @"Write down whether the aftertaste becomes cleaner, sweeter, or drier. That single note will tell you whether the next change should continue in the same direction."]
        ],
        @[
            @[@"Cup Read", [NSString stringWithFormat:@"For %@, the current cup says %@. Treat this as a controlled tuning moment, not a new recipe search.", pouraBeanName, pouraToneRead]],
            @[@"Next Brew", @"Brew it again with the same water amount and temperature. Make the pour slightly more even and use grind as the main adjustment point."],
            @[@"Watch For", @"A useful improvement should show up as better sweetness and a calmer finish. If bitterness rises quickly, the extraction window is getting too narrow."]
        ]
    ];
    NSArray<NSArray<NSString *> *> *pouraChosenMarks = pouraCoachDrafts[arc4random_uniform((uint32_t)pouraCoachDrafts.count)];
    NSString *pouraSuggestion = PouraIdealCupPackSuggestion(pouraChosenMarks);
    if (pouraBrew.nextAdjustment.length) {
        NSString *pouraOwnMove = [NSString stringWithFormat:@"Your own planned adjustment was: %@. Use that as the main experiment if it changes only one variable; if it changes several things, split it into two brews so the taste result stays readable.", pouraBrew.nextAdjustment];
        pouraSuggestion = [pouraSuggestion stringByAppendingFormat:@"%@%@", PouraIdealCupPourBreak, PouraIdealCupPackSuggestion(@[@[@"Your Note", pouraOwnMove]])];
    }
    return pouraSuggestion;
}

static UIStackView *PouraStoryStack(CGFloat pouraSpacing) {
    UIStackView *stack = [[UIStackView alloc] init];
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    stack.axis = UILayoutConstraintAxisVertical;
    stack.spacing = pouraSpacing;
    return stack;
}

static UIView *PouraMemoryCardWithViews(NSArray<UIView *> *views) {
    UIView *card = [[UIView alloc] init];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    [PouraTheme pouraStyleStoryCard:card];
    UIStackView *stack = PouraStoryStack(13);
    for (UIView *view in views) { [stack addArrangedSubview:view]; }
    [card addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [stack.topAnchor constraintEqualToAnchor:card.topAnchor constant:18],
        [stack.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:18],
        [stack.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-18],
        [stack.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-18]
    ]];
    return card;
}

static UITableViewCell *PouraQuietCupCell(NSString *message) {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    cell.backgroundColor = UIColor.clearColor;
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    UILabel *label = [PouraTheme pouraLabelWithText:message font:[PouraTheme pouraBodyFont] color:UIColor.secondaryLabelColor];
    label.textAlignment = NSTextAlignmentCenter;
    UIView *card = PouraMemoryCardWithViews(@[label]);
    [cell.contentView addSubview:card];
    [NSLayoutConstraint activateConstraints:@[
        [card.topAnchor constraintEqualToAnchor:cell.contentView.topAnchor constant:18],
        [card.leadingAnchor constraintEqualToAnchor:cell.contentView.leadingAnchor constant:20],
        [card.trailingAnchor constraintEqualToAnchor:cell.contentView.trailingAnchor constant:-20],
        [card.bottomAnchor constraintEqualToAnchor:cell.contentView.bottomAnchor constant:-18]
    ]];
    return cell;
}

static UITableViewCell *PouraFirstBeanShelfCell(id target, SEL action) {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    cell.backgroundColor = UIColor.clearColor;
    cell.selectionStyle = UITableViewCellSelectionStyleNone;

    UIView *card = [[UIView alloc] init];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    [PouraTheme pouraStyleStoryCard:card];

    UIView *iconWrap = [[UIView alloc] init];
    iconWrap.translatesAutoresizingMaskIntoConstraints = NO;
    iconWrap.backgroundColor = [PouraTheme pouraCoffeeWashColor];
    iconWrap.layer.cornerRadius = 34;
    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"leaf.fill"]];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.tintColor = [PouraTheme pouraCoffeeBrown];
    [iconWrap addSubview:icon];

    UILabel *title = [PouraTheme pouraLabelWithText:@"Start Your Bean Shelf" font:[UIFont systemFontOfSize:30 weight:UIFontWeightBold] color:UIColor.labelColor];
    title.textAlignment = NSTextAlignmentCenter;
    UILabel *body = [PouraTheme pouraLabelWithText:@"Add your first Coffee Bean." font:[PouraTheme pouraBodyFont] color:UIColor.secondaryLabelColor];
    body.textAlignment = NSTextAlignmentCenter;

    UIButton *button = [PouraTheme pouraFilledButtonWithTitle:@"Add Bean"];
    [button addTarget:target action:action forControlEvents:UIControlEventTouchUpInside];

    UIStackView *stack = PouraStoryStack(16);
    stack.alignment = UIStackViewAlignmentFill;
    [stack addArrangedSubview:iconWrap];
    [stack addArrangedSubview:title];
    [stack addArrangedSubview:body];
    [stack addArrangedSubview:button];
    [card addSubview:stack];
    [cell.contentView addSubview:card];
    [NSLayoutConstraint activateConstraints:@[
        [card.topAnchor constraintEqualToAnchor:cell.contentView.topAnchor constant:24],
        [card.leadingAnchor constraintEqualToAnchor:cell.contentView.leadingAnchor constant:20],
        [card.trailingAnchor constraintEqualToAnchor:cell.contentView.trailingAnchor constant:-20],
        [card.bottomAnchor constraintEqualToAnchor:cell.contentView.bottomAnchor constant:-24],
        [stack.topAnchor constraintEqualToAnchor:card.topAnchor constant:28],
        [stack.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:22],
        [stack.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-22],
        [stack.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-28],
        [iconWrap.widthAnchor constraintEqualToConstant:68],
        [iconWrap.heightAnchor constraintEqualToConstant:68],
        [iconWrap.centerXAnchor constraintEqualToAnchor:stack.centerXAnchor],
        [icon.centerXAnchor constraintEqualToAnchor:iconWrap.centerXAnchor],
        [icon.centerYAnchor constraintEqualToAnchor:iconWrap.centerYAnchor],
        [icon.widthAnchor constraintEqualToConstant:30],
        [icon.heightAnchor constraintEqualToConstant:30]
    ]];
    return cell;
}

static void PouraPresentPouraChoices(UIViewController *host, NSString *title, NSArray<NSString *> *items, void (^pick)(NSString *item)) {
    UIAlertController *sheet = [UIAlertController alertControllerWithTitle:title message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    for (NSString *item in items) {
        [sheet addAction:[UIAlertAction actionWithTitle:item style:UIAlertActionStyleDefault handler:^(__unused UIAlertAction *action) {
            pick(item);
        }]];
    }
    [sheet addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [host presentViewController:sheet animated:YES completion:nil];
}

@implementation PouraRootBarController {
    BOOL _requestedNotifications;
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    if (_requestedNotifications) {
        return;
    }
    _requestedNotifications = YES;
    dispatch_block_t showEntry = self.onFirstAppearance;
    self.onFirstAppearance = nil;
    if (showEntry) showEntry();
    UNAuthorizationOptions options = UNAuthorizationOptionAlert | UNAuthorizationOptionBadge | UNAuthorizationOptionSound;
    [UNUserNotificationCenter.currentNotificationCenter requestAuthorizationWithOptions:options completionHandler:^(BOOL granted, NSError *error) {
    }];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.tabBar.tintColor = [PouraTheme pouraCoffeeBrown];
    self.tabBar.backgroundColor = [PouraTheme pouraCanvasColor];
    [[PouraBrewJournal sharedJournal] sweepPreviewCupsIfNeeded];
    self.viewControllers = @[
        [self pouraTabWithRootController:[PouraBeanShelfController new] cupTitle:@"Beans" cupSymbol:@"leaf"],
        [self pouraTabWithRootController:[PouraBrewHearthController new] cupTitle:@"Brew" cupSymbol:@"cup.and.saucer"],
        [self pouraTabWithRootController:[PouraTuningTrailController new] cupTitle:@"Tuning" cupSymbol:@"slider.horizontal.3"],
        [self pouraTabWithRootController:[PouraTasteProfileController new] cupTitle:@"Taste" cupSymbol:@"chart.bar"]
    ];
}

- (UINavigationController *)pouraTabWithRootController:(UIViewController *)rootController cupTitle:(NSString *)cupTitle cupSymbol:(NSString *)cupSymbol {
    UINavigationController *pouraCupNav = [[UINavigationController alloc] initWithRootViewController:rootController];
    pouraCupNav.tabBarItem = [[UITabBarItem alloc] initWithTitle:cupTitle image:[UIImage systemImageNamed:cupSymbol] selectedImage:nil];
    [PouraTheme pouraStyleNavigationController:pouraCupNav];
    return pouraCupNav;
}

@end

@interface PouraBrewHearthController ()
@property (nonatomic, strong) UIStackView *stackView;
@property (nonatomic, strong) UIButton *cupValueButton;
@end

@implementation PouraBrewHearthController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Brew";
    self.navigationItem.title = @"";
    self.navigationItem.largeTitleDisplayMode = UINavigationItemLargeTitleDisplayModeNever;
    self.view.backgroundColor = [PouraTheme pouraCanvasColor];
    [self pouraPrepareCupValueButton];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(pouraRefreshCupValueButton) name:PouraCupValueBalanceDidChangeNotification object:nil];
    UIScrollView *scroll = [[UIScrollView alloc] init];
    scroll.translatesAutoresizingMaskIntoConstraints = NO;
    scroll.showsVerticalScrollIndicator = NO;
    self.stackView = PouraStoryStack(14);
    [self.view addSubview:scroll];
    [scroll addSubview:self.stackView];
    [NSLayoutConstraint activateConstraints:@[
        [scroll.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor],
        [scroll.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [scroll.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [scroll.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [self.stackView.topAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.topAnchor constant:10],
        [self.stackView.leadingAnchor constraintEqualToAnchor:scroll.frameLayoutGuide.leadingAnchor constant:12],
        [self.stackView.trailingAnchor constraintEqualToAnchor:scroll.frameLayoutGuide.trailingAnchor constant:-12],
        [self.stackView.bottomAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.bottomAnchor constant:-24]
    ]];
    [self.stackView addArrangedSubview:[self brewStartCard]];
}

- (void)dealloc {
    [NSNotificationCenter.defaultCenter removeObserver:self];
}

- (void)viewWillAppear:(BOOL)animated {
    [self.navigationController.navigationBar setPrefersLargeTitles:NO];
    self.navigationItem.largeTitleDisplayMode = UINavigationItemLargeTitleDisplayModeNever;
    [super viewWillAppear:animated];
    [self pouraRefreshCupValueButton];
    [self refreshCards];
}

- (void)pouraPrepareCupValueButton {
    self.cupValueButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.cupValueButton.titleLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
    self.cupValueButton.tintColor = [PouraTheme pouraCoffeeBrown];
    self.cupValueButton.backgroundColor = [PouraTheme pouraParchmentColor];
    self.cupValueButton.layer.cornerRadius = 18;
    self.cupValueButton.layer.masksToBounds = YES;
    self.cupValueButton.contentEdgeInsets = UIEdgeInsetsMake(8, 12, 8, 13);
    UIImageSymbolConfiguration *pouraCupValueSymbol = [UIImageSymbolConfiguration configurationWithPointSize:15 weight:UIImageSymbolWeightSemibold];
    [self.cupValueButton setImage:[[UIImage systemImageNamed:@"centsign.circle"] imageWithConfiguration:pouraCupValueSymbol] forState:UIControlStateNormal];
    self.cupValueButton.imageEdgeInsets = UIEdgeInsetsMake(0, -2, 0, 4);
    [self.cupValueButton addTarget:self action:@selector(openBrewCreditShelf) forControlEvents:UIControlEventTouchUpInside];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithCustomView:self.cupValueButton];
    [self pouraRefreshCupValueButton];
}

- (void)pouraRefreshCupValueButton {
    NSString *pouraBalanceText = [NSString stringWithFormat:@"%ld Coins", (long)[PouraCupValueBank sharedBank].cupValueBalance];
    [self.cupValueButton setTitle:pouraBalanceText forState:UIControlStateNormal];
}

- (void)openBrewCreditShelf {
    [self.navigationController pushViewController:[PouraBrewCreditShelfController new] animated:YES];
}

- (void)refreshCards {
    while (self.stackView.arrangedSubviews.count > 1) {
        UIView *view = self.stackView.arrangedSubviews.lastObject;
        [self.stackView removeArrangedSubview:view];
        [view removeFromSuperview];
    }
    CoffeeBean *bean = [PouraBeanCellar sharedCellar].freshestShelfBean;
    BrewTry *brew = [PouraBrewJournal sharedJournal].latestBrewTry;
    NSUInteger brewCount = [[PouraBrewJournal sharedJournal] allBrewTriesSortedByRating:NO].count;
    [self.stackView addArrangedSubview:[self idealCupGuideEntryCardWithBrewCount:brewCount]];
    [self.stackView addArrangedSubview:[self brewRhythmCardWithBeanCount:[PouraBeanCellar sharedCellar].allShelfBeans.count brew:brew brewCount:brewCount]];
    if (!bean && !brew) {
        [self.stackView addArrangedSubview:[self brewEmptyCard]];
        return;
    }
    [self.stackView addArrangedSubview:[self brewSectionHeader:@"Recently shaped"]];
    if (bean) {
        UIView *beanCard = [self brewSummaryCardWithTitle:@"Recent Bean" pouraValue:PouraCupText(bean.name) pouraDetail:[NSString stringWithFormat:@"%@  /  %@", PouraCupText(bean.origin), PouraCupText(bean.roastLevel)] pouraSymbol:@"leaf.fill"];
        [self makeBrewHomeCard:beanCard tappableWithAction:@selector(openRecentBean)];
        [self.stackView addArrangedSubview:beanCard];
    }
    if (brew) {
        NSString *detail = [NSString stringWithFormat:@"%@  %@/5", PouraCupText(brew.method), brew.rating ?: @0];
        UIView *brewCard = [self brewSummaryCardWithTitle:@"Recent Brew Try" pouraValue:PouraCupText(brew.beanName) pouraDetail:detail pouraSymbol:@"cup.and.saucer.fill"];
        [self makeBrewHomeCard:brewCard tappableWithAction:@selector(openRecentBrew)];
        [self.stackView addArrangedSubview:brewCard];
    }
}

- (void)makeBrewHomeCard:(UIView *)card tappableWithAction:(SEL)action {
    card.userInteractionEnabled = YES;
    [card addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:action]];
}

- (void)openRecentBean {
    CoffeeBean *bean = [PouraBeanCellar sharedCellar].freshestShelfBean;
    if (!bean) { return; }
    [self.navigationController.navigationBar setPrefersLargeTitles:NO];
    [self.navigationController.navigationBar layoutIfNeeded];
    PouraBeanStoryController *story = [[PouraBeanStoryController alloc] initWithBean:bean];
    story.navigationItem.largeTitleDisplayMode = UINavigationItemLargeTitleDisplayModeNever;
    [self.navigationController pushViewController:story animated:YES];
}

- (void)openRecentBrew {
    BrewTry *brew = [PouraBrewJournal sharedJournal].latestBrewTry;
    if (!brew) { return; }
    [self.navigationController pushViewController:[[PouraBrewStoryController alloc] initWithBrew:brew] animated:YES];
}

- (UIView *)brewStartCard {
    UIView *card = [[UIView alloc] init];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    [PouraTheme pouraStyleStoryCard:card];

    UIView *iconWrap = [[UIView alloc] init];
    iconWrap.translatesAutoresizingMaskIntoConstraints = NO;
    iconWrap.backgroundColor = [PouraTheme pouraCoffeeWashColor];
    iconWrap.layer.cornerRadius = 30;
    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"drop.fill"]];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.tintColor = [PouraTheme pouraCoffeeBrown];
    [iconWrap addSubview:icon];

    UILabel *title = [PouraTheme pouraLabelWithText:@"Brew your own taste." font:[UIFont systemFontOfSize:29 weight:UIFontWeightBold] color:UIColor.labelColor];
    UILabel *caption = [PouraTheme pouraLabelWithText:@"Record this cup while the taste is clear." font:[UIFont systemFontOfSize:15 weight:UIFontWeightMedium] color:UIColor.secondaryLabelColor];
    UIButton *button = [PouraTheme pouraFilledButtonWithTitle:@"Start a Brew Try"];
    [button addTarget:self action:@selector(startBrew) forControlEvents:UIControlEventTouchUpInside];

    UIStackView *copy = PouraStoryStack(6);
    [copy addArrangedSubview:title];
    [copy addArrangedSubview:caption];
    UIStackView *stack = PouraStoryStack(18);
    [stack addArrangedSubview:iconWrap];
    [stack addArrangedSubview:copy];
    [stack addArrangedSubview:button];
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    [card addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [iconWrap.widthAnchor constraintEqualToConstant:60],
        [iconWrap.heightAnchor constraintEqualToConstant:60],
        [icon.widthAnchor constraintEqualToConstant:25],
        [icon.heightAnchor constraintEqualToConstant:25],
        [icon.centerXAnchor constraintEqualToAnchor:iconWrap.centerXAnchor],
        [icon.centerYAnchor constraintEqualToAnchor:iconWrap.centerYAnchor],
        [stack.topAnchor constraintEqualToAnchor:card.topAnchor constant:22],
        [stack.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:20],
        [stack.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-20],
        [stack.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-22]
    ]];
    return card;
}

- (UIView *)idealCupGuideEntryCardWithBrewCount:(NSUInteger)brewCount {
    UIView *card = [[UIView alloc] init];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    [PouraTheme pouraStyleStoryCard:card];

    UIView *iconWrap = [[UIView alloc] init];
    iconWrap.translatesAutoresizingMaskIntoConstraints = NO;
    iconWrap.backgroundColor = [PouraTheme pouraCoffeeWashColor];
    iconWrap.layer.cornerRadius = 28;
    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"sparkles"]];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.tintColor = [PouraTheme pouraCoffeeBrown];
    [iconWrap addSubview:icon];

    UILabel *title = [PouraTheme pouraLabelWithText:@"Coffee Coach" font:[UIFont systemFontOfSize:23 weight:UIFontWeightBold] color:UIColor.labelColor];
    UILabel *caption = [PouraTheme pouraLabelWithText:brewCount ? @"Choose a Brew Try and get a next-cup suggestion." : @"Record a Brew Try first, then ask Coffee Coach." font:[UIFont systemFontOfSize:14 weight:UIFontWeightMedium] color:UIColor.secondaryLabelColor];
    UIStackView *copy = PouraStoryStack(5);
    [copy addArrangedSubview:title];
    [copy addArrangedSubview:caption];

    UIButton *button = [PouraTheme pouraPillButtonWithTitle:brewCount ? @"Ask Coffee Coach" : @"Start a Brew Try" systemImage:brewCount ? @"sparkles" : @"plus"];
    [button addTarget:self action:brewCount ? @selector(openIdealCupGuidePicker) : @selector(startBrew) forControlEvents:UIControlEventTouchUpInside];

    UIStackView *row = [[UIStackView alloc] initWithArrangedSubviews:@[iconWrap, copy]];
    row.translatesAutoresizingMaskIntoConstraints = NO;
    row.axis = UILayoutConstraintAxisHorizontal;
    row.spacing = 14;
    row.alignment = UIStackViewAlignmentTop;
    UIStackView *stack = PouraStoryStack(16);
    [stack addArrangedSubview:row];
    [stack addArrangedSubview:button];
    [card addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [iconWrap.widthAnchor constraintEqualToConstant:56],
        [iconWrap.heightAnchor constraintEqualToConstant:56],
        [icon.widthAnchor constraintEqualToConstant:24],
        [icon.heightAnchor constraintEqualToConstant:24],
        [icon.centerXAnchor constraintEqualToAnchor:iconWrap.centerXAnchor],
        [icon.centerYAnchor constraintEqualToAnchor:iconWrap.centerYAnchor],
        [stack.topAnchor constraintEqualToAnchor:card.topAnchor constant:20],
        [stack.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:18],
        [stack.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-18],
        [stack.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-20]
    ]];
    return card;
}

- (void)openIdealCupGuidePicker {
    [self.navigationController pushViewController:[PouraIdealCupGuidePickerController new] animated:YES];
}

- (UIView *)brewRhythmCardWithBeanCount:(NSUInteger)beanCount brew:(BrewTry *)brew brewCount:(NSUInteger)brewCount {
    UIView *card = [[UIView alloc] init];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    [PouraTheme pouraStyleStoryCard:card];
    UIStackView *stats = [[UIStackView alloc] initWithArrangedSubviews:@[
        [self brewStatTileWithPouraValue:[NSString stringWithFormat:@"%lu", (unsigned long)brewCount] pouraLabel:@"Brew Tries"],
        [self brewStatTileWithPouraValue:[NSString stringWithFormat:@"%lu", (unsigned long)beanCount] pouraLabel:@"Beans"],
        [self brewStatTileWithPouraValue:brew ? [NSString stringWithFormat:@"%@/5", brew.rating ?: @0] : @"-" pouraLabel:@"Last Rating"]
    ]];
    stats.translatesAutoresizingMaskIntoConstraints = NO;
    stats.axis = UILayoutConstraintAxisHorizontal;
    stats.spacing = 10;
    stats.distribution = UIStackViewDistributionFillEqually;
    [card addSubview:stats];
    [NSLayoutConstraint activateConstraints:@[
        [stats.topAnchor constraintEqualToAnchor:card.topAnchor constant:16],
        [stats.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:16],
        [stats.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-16],
        [stats.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-16]
    ]];
    return card;
}

- (UIView *)brewStatTileWithPouraValue:(NSString *)value pouraLabel:(NSString *)label {
    UIView *tile = [[UIView alloc] init];
    tile.translatesAutoresizingMaskIntoConstraints = NO;
    tile.backgroundColor = [PouraTheme pouraParchmentColor];
    tile.layer.cornerRadius = 16;
    UILabel *valueLabel = [PouraTheme pouraLabelWithText:value font:[UIFont systemFontOfSize:18 weight:UIFontWeightBold] color:UIColor.labelColor];
    valueLabel.textAlignment = NSTextAlignmentCenter;
    valueLabel.numberOfLines = 1;
    valueLabel.adjustsFontSizeToFitWidth = YES;
    valueLabel.minimumScaleFactor = 0.62;
    UILabel *labelView = [PouraTheme pouraLabelWithText:label font:[UIFont systemFontOfSize:11 weight:UIFontWeightBold] color:UIColor.secondaryLabelColor];
    labelView.textAlignment = NSTextAlignmentCenter;
    labelView.numberOfLines = 1;
    UIStackView *stack = PouraStoryStack(4);
    [stack addArrangedSubview:valueLabel];
    [stack addArrangedSubview:labelView];
    [tile addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [tile.heightAnchor constraintGreaterThanOrEqualToConstant:72],
        [stack.topAnchor constraintEqualToAnchor:tile.topAnchor constant:13],
        [stack.leadingAnchor constraintEqualToAnchor:tile.leadingAnchor constant:8],
        [stack.trailingAnchor constraintEqualToAnchor:tile.trailingAnchor constant:-8],
        [stack.bottomAnchor constraintEqualToAnchor:tile.bottomAnchor constant:-13]
    ]];
    return tile;
}

- (UIView *)brewSectionHeader:(NSString *)text {
    UIView *wrap = [[UIView alloc] init];
    wrap.translatesAutoresizingMaskIntoConstraints = NO;
    UILabel *label = [PouraTheme pouraLabelWithText:[text uppercaseString] font:[UIFont systemFontOfSize:12 weight:UIFontWeightBold] color:UIColor.secondaryLabelColor];
    [wrap addSubview:label];
    [NSLayoutConstraint activateConstraints:@[
        [label.topAnchor constraintEqualToAnchor:wrap.topAnchor constant:10],
        [label.leadingAnchor constraintEqualToAnchor:wrap.leadingAnchor constant:8],
        [label.trailingAnchor constraintEqualToAnchor:wrap.trailingAnchor constant:-8],
        [label.bottomAnchor constraintEqualToAnchor:wrap.bottomAnchor constant:-2]
    ]];
    return wrap;
}

- (UIView *)brewSummaryCardWithTitle:(NSString *)title pouraValue:(NSString *)value pouraDetail:(NSString *)detail pouraSymbol:(NSString *)symbol {
    UIView *card = [[UIView alloc] init];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    [PouraTheme pouraStyleStoryCard:card];
    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:symbol]];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.tintColor = [PouraTheme pouraCoffeeBrown];
    icon.contentMode = UIViewContentModeScaleAspectFit;
    UILabel *titleLabel = [PouraTheme pouraLabelWithText:title font:[UIFont systemFontOfSize:12 weight:UIFontWeightBold] color:UIColor.secondaryLabelColor];
    UILabel *valueLabel = [PouraTheme pouraLabelWithText:value font:[UIFont systemFontOfSize:21 weight:UIFontWeightBold] color:UIColor.labelColor];
    valueLabel.numberOfLines = 1;
    valueLabel.lineBreakMode = NSLineBreakByTruncatingTail;
    UILabel *detailLabel = [PouraTheme pouraLabelWithText:detail font:[UIFont systemFontOfSize:14 weight:UIFontWeightMedium] color:UIColor.secondaryLabelColor];
    detailLabel.numberOfLines = 1;
    detailLabel.lineBreakMode = NSLineBreakByTruncatingTail;
    UIStackView *copy = PouraStoryStack(5);
    [copy addArrangedSubview:titleLabel];
    [copy addArrangedSubview:valueLabel];
    [copy addArrangedSubview:detailLabel];
    UIImageView *chevron = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"chevron.right"]];
    chevron.translatesAutoresizingMaskIntoConstraints = NO;
    chevron.tintColor = [PouraTheme pouraCoffeeBrown];
    chevron.contentMode = UIViewContentModeScaleAspectFit;
    UIStackView *row = [[UIStackView alloc] initWithArrangedSubviews:@[icon, copy, chevron]];
    row.translatesAutoresizingMaskIntoConstraints = NO;
    row.axis = UILayoutConstraintAxisHorizontal;
    row.spacing = 13;
    row.alignment = UIStackViewAlignmentCenter;
    [card addSubview:row];
    [NSLayoutConstraint activateConstraints:@[
        [card.heightAnchor constraintEqualToConstant:104],
        [icon.widthAnchor constraintEqualToConstant:28],
        [icon.heightAnchor constraintEqualToConstant:28],
        [chevron.widthAnchor constraintEqualToConstant:12],
        [chevron.heightAnchor constraintEqualToConstant:18],
        [row.topAnchor constraintEqualToAnchor:card.topAnchor constant:16],
        [row.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:18],
        [row.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-18],
        [row.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-16]
    ]];
    return card;
}

- (UIView *)brewEmptyCard {
    return [self brewSummaryCardWithTitle:@"Start Here" pouraValue:@"No Brew Tries Yet" pouraDetail:@"Start your first Brew Try and learn what makes your cup better." pouraSymbol:@"sparkles"];
}

- (void)startBrew {
    if ([PouraBeanCellar sharedCellar].allShelfBeans.count == 0) {
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Add Bean" message:@"Please add a Coffee Bean before saving a Brew Try." preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"Add Bean" style:UIAlertActionStyleDefault handler:^(__unused UIAlertAction *action) {
            [self.navigationController pushViewController:[[PouraBeanComposerController alloc] initWithBean:nil] animated:YES];
        }]];
        [alert addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
        [self presentViewController:alert animated:YES completion:nil];
        return;
    }
    [self.navigationController pushViewController:[PouraBrewDraftController new] animated:YES];
}

@end

@implementation PouraBrewCreditShelfController {
    NSDictionary<NSString *, SKProduct *> *_brewCreditProductsByIdentifier;
    BOOL _brewCreditPouring;
    NSString *_brewCreditMessage;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Recharge Coins";
    self.navigationItem.largeTitleDisplayMode = UINavigationItemLargeTitleDisplayModeNever;
    self.tableView.backgroundColor = [PouraTheme pouraCanvasColor];
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.contentInset = UIEdgeInsetsMake(10, 0, 24, 0);
    [self pouraFetchBrewCreditProducts];
}

- (void)pouraFetchBrewCreditProducts {
    _brewCreditPouring = YES;
    _brewCreditMessage = @"Loading recharge packs...";
    [self.tableView reloadData];
    [[PouraBrewCreditShelf sharedShelf] fetchBrewCreditProductsWithCompletion:^(NSArray<SKProduct *> *pouraBrewCreditProducts, NSError *pouraSteepError) {
        dispatch_async(dispatch_get_main_queue(), ^{
            self->_brewCreditPouring = NO;
            NSMutableDictionary<NSString *, SKProduct *> *pouraProductsByIdentifier = [NSMutableDictionary dictionary];
            for (SKProduct *pouraProduct in pouraBrewCreditProducts) {
                pouraProductsByIdentifier[pouraProduct.productIdentifier] = pouraProduct;
            }
            self->_brewCreditProductsByIdentifier = pouraProductsByIdentifier;
            if (pouraSteepError) {
                self->_brewCreditMessage = pouraSteepError.localizedDescription ?: @"Could not load recharge packs.";
            } else if (pouraBrewCreditProducts.count == 0) {
                self->_brewCreditMessage = @"Purchases will be available after App Store Connect finishes product setup.";
            } else {
                self->_brewCreditMessage = nil;
            }
            [self.tableView reloadData];
        });
    }];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return [PouraBrewCreditShelf sharedShelf].brewCreditProductIdentifiers.count + 1;
}

- (CGFloat)tableView:(UITableView *)tableView estimatedHeightForRowAtIndexPath:(NSIndexPath *)indexPath { return 120; }
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath { return UITableViewAutomaticDimension; }

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row == 0) { return [self brewCreditBalanceCell]; }
    NSString *pouraProductIdentifier = [PouraBrewCreditShelf sharedShelf].brewCreditProductIdentifiers[indexPath.row - 1];
    return [self brewCreditPackCellWithProductIdentifier:pouraProductIdentifier];
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (indexPath.row == 0) { return; }
    NSString *pouraProductIdentifier = [PouraBrewCreditShelf sharedShelf].brewCreditProductIdentifiers[indexPath.row - 1];
    SKProduct *pouraProduct = _brewCreditProductsByIdentifier[pouraProductIdentifier];
    if (!pouraProduct) {
        NSString *message = _brewCreditPouring ? @"Recharge packs are still loading." : (_brewCreditMessage ?: @"This recharge pack is not available yet.");
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Recharge Not Available" message:message preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
        [self presentViewController:alert animated:YES completion:nil];
        return;
    }
    [[PouraBrewCreditShelf sharedShelf] pouraBuyBrewCreditProduct:pouraProduct completion:^(BOOL pouraPurchaseFinished, NSString * _Nullable pouraMessage) {
        dispatch_async(dispatch_get_main_queue(), ^{
            UIAlertController *alert = [UIAlertController alertControllerWithTitle:pouraPurchaseFinished ? @"Recharge Complete" : @"Recharge Not Completed" message:pouraMessage preferredStyle:UIAlertControllerStyleAlert];
            [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
            [self presentViewController:alert animated:YES completion:nil];
            [self.tableView reloadData];
        });
    }];
}

- (UITableViewCell *)brewCreditBalanceCell {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    cell.backgroundColor = UIColor.clearColor;
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    UIView *card = [[UIView alloc] init];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    [PouraTheme pouraStyleStoryCard:card];
    UILabel *title = [PouraTheme pouraLabelWithText:@"Coins Balance" font:[UIFont systemFontOfSize:24 weight:UIFontWeightBold] color:UIColor.labelColor];
    UILabel *value = [PouraTheme pouraLabelWithText:[NSString stringWithFormat:@"%ld Coins", (long)[PouraCupValueBank sharedBank].cupValueBalance] font:[UIFont systemFontOfSize:34 weight:UIFontWeightBold] color:[PouraTheme pouraCoffeeBrown]];
    UILabel *body = [PouraTheme pouraLabelWithText:@"Use Coins for Coffee Coach suggestions." font:[UIFont systemFontOfSize:15 weight:UIFontWeightMedium] color:UIColor.secondaryLabelColor];
    UIStackView *stack = PouraStoryStack(7);
    [stack addArrangedSubview:title];
    [stack addArrangedSubview:value];
    [stack addArrangedSubview:body];
    [card addSubview:stack];
    [cell.contentView addSubview:card];
    [NSLayoutConstraint activateConstraints:@[
        [card.topAnchor constraintEqualToAnchor:cell.contentView.topAnchor constant:8],
        [card.leadingAnchor constraintEqualToAnchor:cell.contentView.leadingAnchor constant:12],
        [card.trailingAnchor constraintEqualToAnchor:cell.contentView.trailingAnchor constant:-12],
        [card.bottomAnchor constraintEqualToAnchor:cell.contentView.bottomAnchor constant:-8],
        [stack.topAnchor constraintEqualToAnchor:card.topAnchor constant:20],
        [stack.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:18],
        [stack.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-18],
        [stack.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-20]
    ]];
    return cell;
}

- (UITableViewCell *)brewCreditPackCellWithProductIdentifier:(NSString *)pouraProductIdentifier {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    cell.backgroundColor = UIColor.clearColor;
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    UIView *card = [[UIView alloc] init];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    [PouraTheme pouraStyleStoryCard:card];
    SKProduct *pouraProduct = _brewCreditProductsByIdentifier[pouraProductIdentifier];
    NSInteger pouraCupValueAmount = [[PouraBrewCreditShelf sharedShelf] cupValueAmountForProductIdentifier:pouraProductIdentifier];
    UILabel *title = [PouraTheme pouraLabelWithText:[NSString stringWithFormat:@"%ld Coins", (long)pouraCupValueAmount] font:[UIFont systemFontOfSize:22 weight:UIFontWeightBold] color:UIColor.labelColor];
    NSString *pouraPriceText = [[PouraBrewCreditShelf sharedShelf] brewCreditPriceTextForProductIdentifier:pouraProductIdentifier];
    if (pouraProduct) {
        NSNumberFormatter *priceFormatter = [[NSNumberFormatter alloc] init];
        priceFormatter.numberStyle = NSNumberFormatterCurrencyStyle;
        priceFormatter.locale = pouraProduct.priceLocale;
        pouraPriceText = [priceFormatter stringFromNumber:pouraProduct.price] ?: pouraPriceText;
    }
    UILabel *price = [PouraTheme pouraLabelWithText:pouraPriceText font:[UIFont systemFontOfSize:16 weight:UIFontWeightSemibold] color:[PouraTheme pouraCoffeeBrown]];
    UIImageView *chevron = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"chevron.right"]];
    chevron.translatesAutoresizingMaskIntoConstraints = NO;
    chevron.tintColor = [PouraTheme pouraCoffeeBrown];
    UIStackView *copy = PouraStoryStack(5);
    [copy addArrangedSubview:title];
    [copy addArrangedSubview:price];
    UIStackView *row = [[UIStackView alloc] initWithArrangedSubviews:@[copy, chevron]];
    row.translatesAutoresizingMaskIntoConstraints = NO;
    row.axis = UILayoutConstraintAxisHorizontal;
    row.spacing = 12;
    row.alignment = UIStackViewAlignmentCenter;
    [card addSubview:row];
    [cell.contentView addSubview:card];
    [NSLayoutConstraint activateConstraints:@[
        [card.topAnchor constraintEqualToAnchor:cell.contentView.topAnchor constant:6],
        [card.leadingAnchor constraintEqualToAnchor:cell.contentView.leadingAnchor constant:12],
        [card.trailingAnchor constraintEqualToAnchor:cell.contentView.trailingAnchor constant:-12],
        [card.bottomAnchor constraintEqualToAnchor:cell.contentView.bottomAnchor constant:-6],
        [chevron.widthAnchor constraintEqualToConstant:12],
        [chevron.heightAnchor constraintEqualToConstant:18],
        [row.topAnchor constraintEqualToAnchor:card.topAnchor constant:18],
        [row.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:18],
        [row.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-18],
        [row.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-18]
    ]];
    return cell;
}

@end

@implementation PouraIdealCupGuidePickerController {
    NSArray<BrewTry *> *_idealCupBrews;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Choose Brew Try";
    self.navigationItem.largeTitleDisplayMode = UINavigationItemLargeTitleDisplayModeNever;
    self.tableView.backgroundColor = [PouraTheme pouraCanvasColor];
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.contentInset = UIEdgeInsetsMake(8, 0, 24, 0);
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    _idealCupBrews = [[PouraBrewJournal sharedJournal] allBrewTriesSortedByRating:NO];
    [self.tableView reloadData];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return _idealCupBrews.count ?: 1;
}

- (CGFloat)tableView:(UITableView *)tableView estimatedHeightForRowAtIndexPath:(NSIndexPath *)indexPath { return 118; }
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath { return UITableViewAutomaticDimension; }

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (_idealCupBrews.count == 0) { return PouraQuietCupCell(@"Record a Brew Try first, then ask Coffee Coach."); }
    BrewTry *pouraBrew = _idealCupBrews[indexPath.row];
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    cell.backgroundColor = UIColor.clearColor;
    cell.selectionStyle = UITableViewCellSelectionStyleDefault;
    UIView *card = [self idealCupBrewChoiceCard:pouraBrew];
    [cell.contentView addSubview:card];
    [NSLayoutConstraint activateConstraints:@[
        [card.topAnchor constraintEqualToAnchor:cell.contentView.topAnchor constant:6],
        [card.leadingAnchor constraintEqualToAnchor:cell.contentView.leadingAnchor constant:12],
        [card.trailingAnchor constraintEqualToAnchor:cell.contentView.trailingAnchor constant:-12],
        [card.bottomAnchor constraintEqualToAnchor:cell.contentView.bottomAnchor constant:-6]
    ]];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (_idealCupBrews.count == 0) { return; }
    [self.navigationController pushViewController:[[PouraIdealCupGuideController alloc] initWithBrewTry:_idealCupBrews[indexPath.row]] animated:YES];
}

- (UIView *)idealCupBrewChoiceCard:(BrewTry *)pouraBrew {
    UIView *card = [[UIView alloc] init];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    [PouraTheme pouraStyleStoryCard:card];
    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"cup.and.saucer.fill"]];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.tintColor = [PouraTheme pouraCoffeeBrown];
    UILabel *title = [PouraTheme pouraLabelWithText:PouraCupText(pouraBrew.beanName) font:[UIFont systemFontOfSize:20 weight:UIFontWeightBold] color:UIColor.labelColor];
    UILabel *detail = [PouraTheme pouraLabelWithText:[NSString stringWithFormat:@"%@  /  %@  /  %@/5", PouraCupText(pouraBrew.method), [PouraBrewClock pouraShortCupDate:pouraBrew.createdAt], pouraBrew.rating ?: @0] font:[UIFont systemFontOfSize:14 weight:UIFontWeightMedium] color:UIColor.secondaryLabelColor];
    UIImageView *chevron = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"chevron.right"]];
    chevron.translatesAutoresizingMaskIntoConstraints = NO;
    chevron.tintColor = [PouraTheme pouraCoffeeBrown];
    UIStackView *copy = PouraStoryStack(4);
    [copy addArrangedSubview:title];
    [copy addArrangedSubview:detail];
    UIStackView *row = [[UIStackView alloc] initWithArrangedSubviews:@[icon, copy, chevron]];
    row.translatesAutoresizingMaskIntoConstraints = NO;
    row.axis = UILayoutConstraintAxisHorizontal;
    row.spacing = 13;
    row.alignment = UIStackViewAlignmentCenter;
    [card addSubview:row];
    [NSLayoutConstraint activateConstraints:@[
        [icon.widthAnchor constraintEqualToConstant:26],
        [icon.heightAnchor constraintEqualToConstant:26],
        [chevron.widthAnchor constraintEqualToConstant:12],
        [chevron.heightAnchor constraintEqualToConstant:18],
        [row.topAnchor constraintEqualToAnchor:card.topAnchor constant:18],
        [row.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:18],
        [row.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-18],
        [row.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-18]
    ]];
    return card;
}

@end

@interface PouraIdealCupGuideController ()
@property (nonatomic, strong) BrewTry *idealCupBrewTry;
@property (nonatomic, strong) UIButton *idealCupAction;
@end

@interface PouraIdealCupResultController : UIViewController
- (instancetype)initWithBrewTry:(BrewTry *)pouraBrewTry suggestion:(NSString *)pouraSuggestion;
@end

@implementation PouraIdealCupGuideController

- (instancetype)initWithBrewTry:(BrewTry *)brewTry {
    self = [super init];
    if (self) { _idealCupBrewTry = brewTry; }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Coffee Coach";
    self.navigationItem.largeTitleDisplayMode = UINavigationItemLargeTitleDisplayModeNever;
    self.view.backgroundColor = [PouraTheme pouraCanvasColor];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(idealCupRefreshActionState) name:PouraCupValueBalanceDidChangeNotification object:nil];

    UIScrollView *scroll = [UIScrollView new];
    scroll.translatesAutoresizingMaskIntoConstraints = NO;
    UIStackView *stack = PouraStoryStack(14);
    [self.view addSubview:scroll];
    [scroll addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [scroll.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor],
        [scroll.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [scroll.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [scroll.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [stack.topAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.topAnchor constant:14],
        [stack.leadingAnchor constraintEqualToAnchor:scroll.frameLayoutGuide.leadingAnchor constant:12],
        [stack.trailingAnchor constraintEqualToAnchor:scroll.frameLayoutGuide.trailingAnchor constant:-12],
        [stack.bottomAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.bottomAnchor constant:-28]
    ]];
    [stack addArrangedSubview:[self idealCupHeroCard]];
    [stack addArrangedSubview:[self idealCupAskCard]];
}

- (void)dealloc {
    [NSNotificationCenter.defaultCenter removeObserver:self];
}

- (UIView *)idealCupHeroCard {
    UIView *card = [[UIView alloc] init];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    [PouraTheme pouraStyleStoryCard:card];
    UILabel *title = [PouraTheme pouraLabelWithText:@"Coffee Coach" font:[UIFont systemFontOfSize:29 weight:UIFontWeightBold] color:UIColor.labelColor];
    NSString *captionText = [NSString stringWithFormat:@"%@  /  %@  /  %@/5", PouraCupText(self.idealCupBrewTry.beanName), PouraCupText(self.idealCupBrewTry.method), self.idealCupBrewTry.rating ?: @0];
    UILabel *caption = [PouraTheme pouraLabelWithText:captionText font:[UIFont systemFontOfSize:15 weight:UIFontWeightMedium] color:UIColor.secondaryLabelColor];
    UILabel *cost = [PouraTheme pouraLabelWithText:[NSString stringWithFormat:@"Ask Again: %ld Coins", (long)PouraIdealCupGuideCost] font:[UIFont systemFontOfSize:13 weight:UIFontWeightBold] color:[PouraTheme pouraCoffeeBrown]];
    UIStackView *stack = PouraStoryStack(7);
    [stack addArrangedSubview:title];
    [stack addArrangedSubview:caption];
    [stack addArrangedSubview:cost];
    [card addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [stack.topAnchor constraintEqualToAnchor:card.topAnchor constant:22],
        [stack.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:20],
        [stack.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-20],
        [stack.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-22]
    ]];
    return card;
}

- (UIView *)idealCupAskCard {
    UIView *card = [[UIView alloc] init];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    [PouraTheme pouraStyleStoryCard:card];
    UILabel *title = [PouraTheme pouraLabelWithText:@"Next-cup Suggestion" font:[UIFont systemFontOfSize:22 weight:UIFontWeightBold] color:UIColor.labelColor];
    UILabel *body = [PouraTheme pouraLabelWithText:@"Spend Coins to ask Coffee Coach for a next-cup suggestion based on this Brew Try." font:[UIFont systemFontOfSize:15 weight:UIFontWeightMedium] color:UIColor.secondaryLabelColor];
    self.idealCupAction = [PouraTheme pouraFilledButtonWithTitle:@"Ask Coffee Coach"];
    [self.idealCupAction addTarget:self action:@selector(idealCupConfirmSpend) forControlEvents:UIControlEventTouchUpInside];
    UIStackView *stack = PouraStoryStack(14);
    [stack addArrangedSubview:title];
    [stack addArrangedSubview:body];
    if ([self idealCupStoredSuggestion]) {
        UIButton *pouraStoredAction = [PouraTheme pouraPillButtonWithTitle:@"View Last Suggestion" systemImage:@"doc.text.fill"];
        [pouraStoredAction addTarget:self action:@selector(idealCupOpenStoredSuggestion) forControlEvents:UIControlEventTouchUpInside];
        [stack addArrangedSubview:pouraStoredAction];
    }
    [stack addArrangedSubview:self.idealCupAction];
    [card addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [stack.topAnchor constraintEqualToAnchor:card.topAnchor constant:20],
        [stack.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:18],
        [stack.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-18],
        [stack.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-20]
    ]];
    [self idealCupRefreshActionState];
    return card;
}

- (void)idealCupRefreshActionState {
    NSInteger pouraBalance = [PouraCupValueBank sharedBank].cupValueBalance;
    BOOL pouraHasEnoughValue = pouraBalance >= PouraIdealCupGuideCost;
    self.idealCupAction.enabled = YES;
    self.idealCupAction.alpha = pouraHasEnoughValue ? 1.0 : 0.8;
    if (!pouraHasEnoughValue) {
        [self.idealCupAction setTitle:[NSString stringWithFormat:@"Need %ld Coins", (long)PouraIdealCupGuideCost] forState:UIControlStateNormal];
    } else {
        [self.idealCupAction setTitle:@"Ask Coffee Coach" forState:UIControlStateNormal];
    }
}

- (void)idealCupOpenStoredSuggestion {
    NSString *pouraSuggestion = [self idealCupStoredSuggestion];
    if (!pouraSuggestion.length) { return; }
    [self.navigationController pushViewController:[[PouraIdealCupResultController alloc] initWithBrewTry:self.idealCupBrewTry suggestion:pouraSuggestion] animated:YES];
}

- (void)idealCupConfirmSpend {
    if (![[PouraCupValueBank sharedBank] canSpendCupValueAmount:PouraIdealCupGuideCost]) {
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Not Enough Coins" message:@"Recharge Coins to ask Coffee Coach." preferredStyle:UIAlertControllerStyleAlert];
        [alert addAction:[UIAlertAction actionWithTitle:@"Recharge" style:UIAlertActionStyleDefault handler:^(__unused UIAlertAction *action) {
            [self.navigationController pushViewController:[PouraBrewCreditShelfController new] animated:YES];
        }]];
        [alert addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
        [self presentViewController:alert animated:YES completion:nil];
        return;
    }
    NSString *message = [NSString stringWithFormat:@"Use %ld Coins for a Coffee Coach suggestion?", (long)PouraIdealCupGuideCost];
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Ask Coffee Coach?" message:message preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"Use Coins" style:UIAlertActionStyleDefault handler:^(__unused UIAlertAction *action) {
        [self idealCupPourSuggestion];
    }]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)idealCupPourSuggestion {
    NSString *suggestion = PouraIdealCupFreshSuggestion(self.idealCupBrewTry);
    if (![[beanArchive dripTray] doseComparison:-PouraIdealCupGuideCost freshHay:suggestion keyLime:[self idealCupSuggestionKey]]) return;
    [NSNotificationCenter.defaultCenter postNotificationName:PouraCupValueBalanceDidChangeNotification object:self];
    [self.navigationController pushViewController:[[PouraIdealCupResultController alloc] initWithBrewTry:self.idealCupBrewTry suggestion:suggestion] animated:YES];
    [self idealCupRefreshActionState];
}

- (NSString *)idealCupStoredSuggestion {
    NSString *pouraSuggestion = [[beanArchive dripTray] favoriteBrewStyle:[self idealCupSuggestionKey]];
    if (pouraSuggestion.length && ![pouraSuggestion containsString:PouraIdealCupPourBreak]) {
        [[beanArchive dripTray] pulpSeparator:@[[self idealCupSuggestionKey]]];
        return nil;
    }
    return pouraSuggestion;
}

- (NSString *)idealCupSuggestionKey {
    return PouraIdealCupSuggestionKey(self.idealCupBrewTry);
}

@end

@interface PouraIdealCupResultController ()
@property (nonatomic, strong) BrewTry *idealCupBrewTry;
@property (nonatomic, copy) NSString *idealCupSuggestion;
@end

@implementation PouraIdealCupResultController

- (instancetype)initWithBrewTry:(BrewTry *)pouraBrewTry suggestion:(NSString *)pouraSuggestion {
    self = [super init];
    if (self) {
        _idealCupBrewTry = pouraBrewTry;
        _idealCupSuggestion = [pouraSuggestion copy];
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Coffee Coach";
    self.navigationItem.largeTitleDisplayMode = UINavigationItemLargeTitleDisplayModeNever;
    self.view.backgroundColor = [PouraTheme pouraCanvasColor];

    UIScrollView *scroll = [UIScrollView new];
    scroll.translatesAutoresizingMaskIntoConstraints = NO;
    UIStackView *stack = PouraStoryStack(14);
    [self.view addSubview:scroll];
    [scroll addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [scroll.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor],
        [scroll.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [scroll.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [scroll.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [stack.topAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.topAnchor constant:14],
        [stack.leadingAnchor constraintEqualToAnchor:scroll.frameLayoutGuide.leadingAnchor constant:12],
        [stack.trailingAnchor constraintEqualToAnchor:scroll.frameLayoutGuide.trailingAnchor constant:-12],
        [stack.bottomAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.bottomAnchor constant:-28]
    ]];
    [stack addArrangedSubview:[self idealCupResultHeroCard]];
    [stack addArrangedSubview:[self idealCupResultSuggestionCard]];
}

- (UIView *)idealCupResultHeroCard {
    UIView *card = [[UIView alloc] init];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    [PouraTheme pouraStyleStoryCard:card];
    UIView *iconWrap = [[UIView alloc] init];
    iconWrap.translatesAutoresizingMaskIntoConstraints = NO;
    iconWrap.backgroundColor = [PouraTheme pouraCoffeeWashColor];
    iconWrap.layer.cornerRadius = 30;
    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"sparkles"]];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.tintColor = [PouraTheme pouraCoffeeBrown];
    [iconWrap addSubview:icon];
    UILabel *title = [PouraTheme pouraLabelWithText:@"Coffee Coach" font:[UIFont systemFontOfSize:29 weight:UIFontWeightBold] color:UIColor.labelColor];
    UILabel *caption = [PouraTheme pouraLabelWithText:[NSString stringWithFormat:@"%@  /  %@", PouraCupText(self.idealCupBrewTry.beanName), PouraCupText(self.idealCupBrewTry.method)] font:[UIFont systemFontOfSize:15 weight:UIFontWeightMedium] color:UIColor.secondaryLabelColor];
    UIStackView *copy = PouraStoryStack(5);
    [copy addArrangedSubview:title];
    [copy addArrangedSubview:caption];
    UIStackView *row = [[UIStackView alloc] initWithArrangedSubviews:@[iconWrap, copy]];
    row.translatesAutoresizingMaskIntoConstraints = NO;
    row.axis = UILayoutConstraintAxisHorizontal;
    row.spacing = 15;
    row.alignment = UIStackViewAlignmentTop;
    [card addSubview:row];
    [NSLayoutConstraint activateConstraints:@[
        [iconWrap.widthAnchor constraintEqualToConstant:60],
        [iconWrap.heightAnchor constraintEqualToConstant:60],
        [icon.widthAnchor constraintEqualToConstant:26],
        [icon.heightAnchor constraintEqualToConstant:26],
        [icon.centerXAnchor constraintEqualToAnchor:iconWrap.centerXAnchor],
        [icon.centerYAnchor constraintEqualToAnchor:iconWrap.centerYAnchor],
        [row.topAnchor constraintEqualToAnchor:card.topAnchor constant:22],
        [row.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:20],
        [row.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-20],
        [row.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-22]
    ]];
    return card;
}

- (UIView *)idealCupResultSuggestionCard {
    UIView *card = [[UIView alloc] init];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    [PouraTheme pouraStyleStoryCard:card];
    UILabel *title = [PouraTheme pouraLabelWithText:@"Next-cup Suggestion" font:[UIFont systemFontOfSize:22 weight:UIFontWeightBold] color:UIColor.labelColor];
    UIStackView *stack = PouraStoryStack(16);
    [stack addArrangedSubview:title];
    NSArray<NSString *> *pouraMarks = [self idealCupResultMarks];
    for (NSUInteger idx = 0; idx < pouraMarks.count; idx++) {
        [stack addArrangedSubview:[self idealCupResultMarkView:pouraMarks[idx] pouraIndex:idx + 1]];
    }
    [card addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [stack.topAnchor constraintEqualToAnchor:card.topAnchor constant:20],
        [stack.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:18],
        [stack.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-18],
        [stack.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-20]
    ]];
    return card;
}

- (NSArray<NSString *> *)idealCupResultMarks {
    if (![self.idealCupSuggestion containsString:PouraIdealCupPourBreak]) { return @[]; }
    return [self.idealCupSuggestion componentsSeparatedByString:PouraIdealCupPourBreak];
}

- (UIView *)idealCupResultMarkView:(NSString *)pouraMark pouraIndex:(NSUInteger)pouraIndex {
    NSArray<NSString *> *pouraLines = [pouraMark componentsSeparatedByString:@"\n"];
    NSString *pouraTitle = pouraLines.firstObject ?: @"Cup Read";
    NSMutableArray<NSString *> *pouraBodyLines = [pouraLines mutableCopy];
    if (pouraBodyLines.count) { [pouraBodyLines removeObjectAtIndex:0]; }
    NSString *pouraBody = [pouraBodyLines componentsJoinedByString:@"\n"];

    UIView *wrap = [[UIView alloc] init];
    wrap.translatesAutoresizingMaskIntoConstraints = NO;

    UILabel *number = [PouraTheme pouraLabelWithText:[NSString stringWithFormat:@"%02lu", (unsigned long)pouraIndex] font:[UIFont systemFontOfSize:12 weight:UIFontWeightBold] color:[PouraTheme pouraCoffeeBrown]];
    number.textAlignment = NSTextAlignmentCenter;
    number.backgroundColor = [PouraTheme pouraCoffeeWashColor];
    number.layer.cornerRadius = 14;
    number.layer.masksToBounds = YES;

    UILabel *heading = [PouraTheme pouraLabelWithText:pouraTitle font:[UIFont systemFontOfSize:15 weight:UIFontWeightBold] color:[PouraTheme pouraCoffeeBrown]];
    UILabel *body = [PouraTheme pouraLabelWithText:pouraBody font:[UIFont systemFontOfSize:15 weight:UIFontWeightMedium] color:UIColor.secondaryLabelColor];
    NSMutableParagraphStyle *pouraBodyStyle = [[NSMutableParagraphStyle alloc] init];
    pouraBodyStyle.lineSpacing = 2;
    body.attributedText = [[NSAttributedString alloc] initWithString:pouraBody attributes:@{
        NSFontAttributeName: body.font,
        NSForegroundColorAttributeName: body.textColor,
        NSParagraphStyleAttributeName: pouraBodyStyle
    }];

    UIStackView *copy = PouraStoryStack(5);
    [copy addArrangedSubview:heading];
    [copy addArrangedSubview:body];

    UIStackView *row = [[UIStackView alloc] initWithArrangedSubviews:@[number, copy]];
    row.translatesAutoresizingMaskIntoConstraints = NO;
    row.axis = UILayoutConstraintAxisHorizontal;
    row.alignment = UIStackViewAlignmentTop;
    row.spacing = 12;
    [wrap addSubview:row];
    [NSLayoutConstraint activateConstraints:@[
        [number.widthAnchor constraintEqualToConstant:40],
        [number.heightAnchor constraintEqualToConstant:28],
        [row.topAnchor constraintEqualToAnchor:wrap.topAnchor],
        [row.leadingAnchor constraintEqualToAnchor:wrap.leadingAnchor],
        [row.trailingAnchor constraintEqualToAnchor:wrap.trailingAnchor],
        [row.bottomAnchor constraintEqualToAnchor:wrap.bottomAnchor]
    ]];
    return wrap;
}

@end

@implementation PouraBeanShelfController {
    NSArray<CoffeeBean *> *_beans;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Beans";
    self.navigationItem.title = @"";
    self.navigationItem.largeTitleDisplayMode = UINavigationItemLargeTitleDisplayModeNever;
    self.tableView.backgroundColor = [PouraTheme pouraCanvasColor];
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.contentInset = UIEdgeInsetsMake(8, 0, 24, 0);
    [self.tableView registerClass:PouraBeanShelfCell.class forCellReuseIdentifier:PouraBeanShelfReuseCup];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithImage:[UIImage systemImageNamed:@"plus"] style:UIBarButtonItemStylePlain target:self action:@selector(addBean)];
}

- (void)viewWillAppear:(BOOL)animated {
    [self.navigationController.navigationBar setPrefersLargeTitles:NO];
    self.navigationItem.largeTitleDisplayMode = UINavigationItemLargeTitleDisplayModeNever;
    [super viewWillAppear:animated];
    _beans = [PouraBeanCellar sharedCellar].allShelfBeans;
    [self.tableView reloadData];
}

- (void)addBean {
    [self.navigationController.navigationBar setPrefersLargeTitles:NO];
    [self.navigationController.navigationBar layoutIfNeeded];
    [self.navigationController pushViewController:[[PouraBeanComposerController alloc] initWithBean:nil] animated:YES];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return _beans.count == 0 ? 1 : _beans.count + 1;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath { return UITableViewAutomaticDimension; }
- (CGFloat)tableView:(UITableView *)tableView estimatedHeightForRowAtIndexPath:(NSIndexPath *)indexPath { return 116; }

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (_beans.count == 0) {
        return PouraFirstBeanShelfCell(self, @selector(addBean));
    }
    if (indexPath.row == 0) {
        return [self beanShelfHomeCell];
    }
    PouraBeanShelfCell *cell = [tableView dequeueReusableCellWithIdentifier:PouraBeanShelfReuseCup forIndexPath:indexPath];
    CoffeeBean *bean = _beans[indexPath.row - 1];
    BrewTry *latest = [[PouraBrewJournal sharedJournal] latestBrewTryForBean:bean];
    [cell steepWithCoffeeBean:bean latestBrewTrace:[PouraBrewClock pouraShortCupDate:latest.createdAt]];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (_beans.count == 0 || indexPath.row == 0) { return; }
    [self.navigationController.navigationBar setPrefersLargeTitles:NO];
    [self.navigationController.navigationBar layoutIfNeeded];
    PouraBeanStoryController *story = [[PouraBeanStoryController alloc] initWithBean:_beans[indexPath.row - 1]];
    story.navigationItem.largeTitleDisplayMode = UINavigationItemLargeTitleDisplayModeNever;
    [self.navigationController pushViewController:story animated:YES];
}

- (UITableViewCell *)beanShelfHomeCell {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    cell.backgroundColor = UIColor.clearColor;
    cell.contentView.backgroundColor = UIColor.clearColor;
    cell.selectionStyle = UITableViewCellSelectionStyleNone;

    UIView *card = [[UIView alloc] init];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    [PouraTheme pouraStyleStoryCard:card];

    UIView *iconWrap = [[UIView alloc] init];
    iconWrap.translatesAutoresizingMaskIntoConstraints = NO;
    iconWrap.backgroundColor = [PouraTheme pouraCoffeeWashColor];
    iconWrap.layer.cornerRadius = 28;
    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"leaf.fill"]];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.tintColor = [PouraTheme pouraCoffeeBrown];
    [iconWrap addSubview:icon];

    UILabel *title = [PouraTheme pouraLabelWithText:@"Overview" font:[UIFont systemFontOfSize:28 weight:UIFontWeightBold] color:UIColor.labelColor];
    UIStackView *copy = PouraStoryStack(5);
    [copy addArrangedSubview:title];

    UIStackView *top = [[UIStackView alloc] initWithArrangedSubviews:@[iconWrap, copy]];
    top.translatesAutoresizingMaskIntoConstraints = NO;
    top.axis = UILayoutConstraintAxisHorizontal;
    top.spacing = 15;
    top.alignment = UIStackViewAlignmentTop;

    UIStackView *stats = [[UIStackView alloc] initWithArrangedSubviews:@[
        [self beanShelfStatTileWithPouraValue:[NSString stringWithFormat:@"%lu", (unsigned long)_beans.count] pouraLabel:@"Beans"],
        [self beanShelfStatTileWithPouraValue:[self beanShelfAverageRatingText] pouraLabel:@"Avg Rating"],
        [self beanShelfStatTileWithPouraValue:[self beanShelfRecentBrewText] pouraLabel:@"Recent Brew"]
    ]];
    stats.translatesAutoresizingMaskIntoConstraints = NO;
    stats.axis = UILayoutConstraintAxisHorizontal;
    stats.spacing = 10;
    stats.distribution = UIStackViewDistributionFillEqually;

    UIStackView *stack = PouraStoryStack(18);
    [stack addArrangedSubview:top];
    [stack addArrangedSubview:stats];

    [card addSubview:stack];
    [cell.contentView addSubview:card];
    [NSLayoutConstraint activateConstraints:@[
        [card.topAnchor constraintEqualToAnchor:cell.contentView.topAnchor constant:4],
        [card.leadingAnchor constraintEqualToAnchor:cell.contentView.leadingAnchor constant:12],
        [card.trailingAnchor constraintEqualToAnchor:cell.contentView.trailingAnchor constant:-12],
        [card.bottomAnchor constraintEqualToAnchor:cell.contentView.bottomAnchor constant:-10],
        [iconWrap.widthAnchor constraintEqualToConstant:56],
        [iconWrap.heightAnchor constraintEqualToConstant:56],
        [icon.widthAnchor constraintEqualToConstant:24],
        [icon.heightAnchor constraintEqualToConstant:24],
        [icon.centerXAnchor constraintEqualToAnchor:iconWrap.centerXAnchor],
        [icon.centerYAnchor constraintEqualToAnchor:iconWrap.centerYAnchor],
        [stack.topAnchor constraintEqualToAnchor:card.topAnchor constant:20],
        [stack.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:18],
        [stack.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-18],
        [stack.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-20]
    ]];
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 0.01;
}

- (UIView *)beanShelfStatTileWithPouraValue:(NSString *)value pouraLabel:(NSString *)label {
    UIView *tile = [[UIView alloc] init];
    tile.translatesAutoresizingMaskIntoConstraints = NO;
    tile.backgroundColor = [PouraTheme pouraParchmentColor];
    tile.layer.cornerRadius = 16;
    UILabel *valueLabel = [PouraTheme pouraLabelWithText:value font:[UIFont systemFontOfSize:19 weight:UIFontWeightBold] color:UIColor.labelColor];
    valueLabel.textAlignment = NSTextAlignmentCenter;
    valueLabel.numberOfLines = 1;
    valueLabel.adjustsFontSizeToFitWidth = YES;
    valueLabel.minimumScaleFactor = 0.72;
    UILabel *labelView = [PouraTheme pouraLabelWithText:label font:[UIFont systemFontOfSize:11 weight:UIFontWeightBold] color:UIColor.secondaryLabelColor];
    labelView.textAlignment = NSTextAlignmentCenter;
    labelView.numberOfLines = 1;
    UIStackView *stack = PouraStoryStack(4);
    stack.alignment = UIStackViewAlignmentFill;
    [stack addArrangedSubview:valueLabel];
    [stack addArrangedSubview:labelView];
    [tile addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [tile.heightAnchor constraintGreaterThanOrEqualToConstant:72],
        [stack.topAnchor constraintEqualToAnchor:tile.topAnchor constant:13],
        [stack.leadingAnchor constraintEqualToAnchor:tile.leadingAnchor constant:8],
        [stack.trailingAnchor constraintEqualToAnchor:tile.trailingAnchor constant:-8],
        [stack.bottomAnchor constraintEqualToAnchor:tile.bottomAnchor constant:-13]
    ]];
    return tile;
}

- (NSString *)beanShelfAverageRatingText {
    CGFloat total = 0;
    NSUInteger count = 0;
    for (CoffeeBean *bean in _beans) {
        if (bean.rating.integerValue > 0) {
            total += bean.rating.floatValue;
            count += 1;
        }
    }
    return count ? [NSString stringWithFormat:@"%.1f", total / count] : @"-";
}

- (NSString *)beanShelfRecentBrewText {
    BrewTry *latest = nil;
    for (CoffeeBean *bean in _beans) {
        BrewTry *brew = [[PouraBrewJournal sharedJournal] latestBrewTryForBean:bean];
        if (!latest || [brew.createdAt compare:latest.createdAt] == NSOrderedDescending) {
            latest = brew;
        }
    }
    return latest ? [PouraBrewClock pouraShortCupDate:latest.createdAt] : @"-";
}

@end

@implementation PouraBeanComposerController {
    pourRhythmSketch *_media;
    CoffeeBean *_bean;
    BOOL _isNew;
    UITextField *_nameField; UITextField *_originField; UITextField *_processField; UITextField *_roastLevelField;
    UITextField *_officialField; UITextField *_notesField; UITextField *_gramsField;
    UIButton *_roastChoiceButton;
    UIDatePicker *_roastPicker; UIDatePicker *_openedPicker; PouraTasteDotsView *_ratingView;
}

- (instancetype)initWithBean:(CoffeeBean *)bean {
    self = [super init];
    if (self) { _bean = bean; _isNew = bean == nil; }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    _media = [[pourRhythmSketch alloc] brewRatio:self duplicateSample:_bean roastDegree:NO mapleSap:NO];
    self.title = _isNew ? @"Add Bean" : @"Edit Bean";
    self.view.backgroundColor = [PouraTheme pouraCanvasColor];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"Save" style:UIBarButtonItemStyleDone target:self action:@selector(shelveBean)];
    self.navigationItem.rightBarButtonItem.tintColor = [PouraTheme pouraCoffeeBrown];
    UIScrollView *scroll = [UIScrollView new]; scroll.translatesAutoresizingMaskIntoConstraints = NO;
    UIStackView *stack = PouraStoryStack(18);
    [self.view addSubview:scroll]; [scroll addSubview:stack];
    scroll.keyboardDismissMode = UIScrollViewKeyboardDismissModeInteractive;
    UITapGestureRecognizer *dismissTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(dismissBeanKeyboard)];
    dismissTap.cancelsTouchesInView = NO;
    [scroll addGestureRecognizer:dismissTap];
    [NSLayoutConstraint activateConstraints:@[
        [scroll.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor], [scroll.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor], [scroll.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor], [scroll.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [stack.topAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.topAnchor constant:20], [stack.leadingAnchor constraintEqualToAnchor:scroll.frameLayoutGuide.leadingAnchor constant:20], [stack.trailingAnchor constraintEqualToAnchor:scroll.frameLayoutGuide.trailingAnchor constant:-20], [stack.bottomAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.bottomAnchor constant:-30]
    ]];
    _nameField = [PouraCraftFormKit pouraFieldWithHint:@"Name" keyboard:UIKeyboardTypeDefault]; _nameField.text = _bean.name;
    _originField = [PouraCraftFormKit pouraFieldWithHint:@"Origin" keyboard:UIKeyboardTypeDefault]; _originField.text = _bean.origin;
    _processField = [PouraCraftFormKit pouraFieldWithHint:@"Process" keyboard:UIKeyboardTypeDefault]; _processField.text = _bean.process;
    _roastLevelField = [PouraCraftFormKit pouraFieldWithHint:@"Roast Level" keyboard:UIKeyboardTypeDefault]; _roastLevelField.text = _bean.roastLevel; _roastLevelField.enabled = NO;
    _roastChoiceButton = [self beanChoiceButtonWithTitle:_bean.roastLevel.length ? _bean.roastLevel : @"Choose Roast Level" pouraCaption:@"Roast Level"];
    [_roastChoiceButton addTarget:self action:@selector(chooseRoast) forControlEvents:UIControlEventTouchUpInside];
    _roastPicker = [UIDatePicker new]; _roastPicker.datePickerMode = UIDatePickerModeDate; if (@available(iOS 13.4, *)) { _roastPicker.preferredDatePickerStyle = UIDatePickerStyleCompact; } _roastPicker.date = _bean.roastDate ?: NSDate.date; _roastPicker.maximumDate = NSDate.date;
    _openedPicker = [UIDatePicker new]; _openedPicker.datePickerMode = UIDatePickerModeDate; if (@available(iOS 13.4, *)) { _openedPicker.preferredDatePickerStyle = UIDatePickerStyleCompact; } _openedPicker.date = _bean.openedDate ?: NSDate.date; _openedPicker.maximumDate = NSDate.date;
    _officialField = [PouraCraftFormKit pouraFieldWithHint:@"Official Flavor Notes" keyboard:UIKeyboardTypeDefault]; _officialField.text = _bean.officialFlavorNotes;
    _notesField = [PouraCraftFormKit pouraFieldWithHint:@"User Notes" keyboard:UIKeyboardTypeDefault]; _notesField.text = _bean.userNotes;
    _gramsField = [PouraCraftFormKit pouraFieldWithHint:@"Remaining Grams" keyboard:UIKeyboardTypeDecimalPad]; _gramsField.text = _bean.remainingGrams.stringValue;
    _ratingView = [[PouraTasteDotsView alloc] initWithTasteTitle:@"Rating"]; _ratingView.pouraTasteValue = _bean.rating ? _bean.rating.integerValue : 0;
    for (UITextField *field in @[_nameField, _originField, _processField, _officialField, _notesField]) {
        [self prepareBeanStudioTextField:field];
    }
    [self prepareBeanStudioTextField:_roastLevelField];
    [self prepareBeanStudioTextField:_gramsField];

    [stack addArrangedSubview:[self beanStudioHero]];
    [stack addArrangedSubview:[self beanStudioPanelWithNumber:@"01" pouraTitle:@"Coffee Bean Identity" pouraCaption:@"Name the coffee and where it comes from." pouraContent:[self beanIdentityPanel]]];
    [stack addArrangedSubview:[self beanStudioPanelWithNumber:@"02" pouraTitle:@"Roast Window" pouraCaption:@"Track when this bag starts to open up." pouraContent:[self beanRoastPanel]]];
    [stack addArrangedSubview:[self beanStudioPanelWithNumber:@"03" pouraTitle:@"Taste Memory" pouraCaption:@"Save the notes you want to notice again." pouraContent:[self beanTastePanel]]];
}

- (void)dismissBeanKeyboard {
    [self.view endEditing:YES];
}

- (void)prepareBeanStudioTextField:(UITextField *)field {
    field.backgroundColor = UIColor.clearColor;
    field.layer.cornerRadius = 0;
    field.font = [UIFont systemFontOfSize:17 weight:UIFontWeightSemibold];
    field.textColor = UIColor.labelColor;
    field.leftView = nil;
    field.leftViewMode = UITextFieldViewModeNever;
}

- (UIColor *)beanStudioTint {
    return [UIColor colorWithDynamicProvider:^UIColor *(UITraitCollection *traitCollection) {
        if (traitCollection.userInterfaceStyle == UIUserInterfaceStyleDark) {
            return [UIColor colorWithRed:0.18 green:0.145 blue:0.115 alpha:1.0];
        }
        return [UIColor colorWithRed:0.985 green:0.945 blue:0.875 alpha:1.0];
    }];
}

- (UIView *)beanStudioHero {
    UIView *card = [[UIView alloc] init];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    card.backgroundColor = [UIColor colorWithDynamicProvider:^UIColor *(UITraitCollection *traitCollection) {
        if (traitCollection.userInterfaceStyle == UIUserInterfaceStyleDark) {
            return [UIColor colorWithRed:0.23 green:0.17 blue:0.12 alpha:1.0];
        }
        return [UIColor colorWithRed:0.36 green:0.24 blue:0.16 alpha:1.0];
    }];
    card.layer.cornerRadius = 28;
    card.layer.shadowColor = [PouraTheme pouraCoffeeBrown].CGColor;
    card.layer.shadowOpacity = 0.18;
    card.layer.shadowRadius = 22;
    card.layer.shadowOffset = CGSizeMake(0, 14);

    UILabel *eyebrow = [PouraTheme pouraLabelWithText:_isNew ? @"ADD BEAN" : @"EDIT BEAN" font:[UIFont systemFontOfSize:12 weight:UIFontWeightBold] color:[UIColor colorWithWhite:1 alpha:0.72]];
    UILabel *title = [PouraTheme pouraLabelWithText:@"Build the bean card" font:[UIFont systemFontOfSize:33 weight:UIFontWeightBold] color:UIColor.whiteColor];
    UILabel *body = [PouraTheme pouraLabelWithText:@"Keep origin, roast timing, notes, and your first impression in one warm little shelf." font:[UIFont systemFontOfSize:16 weight:UIFontWeightMedium] color:[UIColor colorWithWhite:1 alpha:0.78]];
    UIStackView *copy = PouraStoryStack(7);
    [copy addArrangedSubview:eyebrow];
    [copy addArrangedSubview:title];
    [copy addArrangedSubview:body];

    UIView *iconWrap = [[UIView alloc] init];
    iconWrap.translatesAutoresizingMaskIntoConstraints = NO;
    iconWrap.backgroundColor = [UIColor colorWithWhite:1 alpha:0.13];
    iconWrap.layer.cornerRadius = 36;
    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"leaf.fill"]];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.tintColor = UIColor.whiteColor;
    [iconWrap addSubview:icon];

    UIStackView *row = [[UIStackView alloc] initWithArrangedSubviews:@[copy, iconWrap]];
    row.translatesAutoresizingMaskIntoConstraints = NO;
    row.axis = UILayoutConstraintAxisHorizontal;
    row.spacing = 18;
    row.alignment = UIStackViewAlignmentCenter;
    [card addSubview:row];
    [NSLayoutConstraint activateConstraints:@[
        [row.topAnchor constraintEqualToAnchor:card.topAnchor constant:24],
        [row.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:22],
        [row.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-22],
        [row.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-24],
        [iconWrap.widthAnchor constraintEqualToConstant:72],
        [iconWrap.heightAnchor constraintEqualToConstant:72],
        [icon.centerXAnchor constraintEqualToAnchor:iconWrap.centerXAnchor],
        [icon.centerYAnchor constraintEqualToAnchor:iconWrap.centerYAnchor],
        [icon.widthAnchor constraintEqualToConstant:32],
        [icon.heightAnchor constraintEqualToConstant:32]
    ]];
    return card;
}

- (UIView *)beanStudioPanelWithNumber:(NSString *)number pouraTitle:(NSString *)title pouraCaption:(NSString *)caption pouraContent:(UIView *)content {
    UIView *panel = [[UIView alloc] init];
    panel.translatesAutoresizingMaskIntoConstraints = NO;
    panel.backgroundColor = [PouraTheme pouraCardColor];
    panel.layer.cornerRadius = 26;
    panel.layer.shadowColor = UIColor.blackColor.CGColor;
    panel.layer.shadowOpacity = 0.08;
    panel.layer.shadowRadius = 20;
    panel.layer.shadowOffset = CGSizeMake(0, 12);

    UILabel *numberLabel = [PouraTheme pouraLabelWithText:number font:[UIFont systemFontOfSize:13 weight:UIFontWeightBold] color:[PouraTheme pouraCoffeeBrown]];
    numberLabel.textAlignment = NSTextAlignmentCenter;
    numberLabel.backgroundColor = [PouraTheme pouraCoffeeWashColor];
    numberLabel.layer.cornerRadius = 15;
    numberLabel.layer.masksToBounds = YES;
    [numberLabel.widthAnchor constraintEqualToConstant:36].active = YES;
    [numberLabel.heightAnchor constraintEqualToConstant:30].active = YES;

    UILabel *titleLabel = [PouraTheme pouraLabelWithText:title font:[UIFont systemFontOfSize:24 weight:UIFontWeightBold] color:UIColor.labelColor];
    UILabel *captionLabel = [PouraTheme pouraLabelWithText:caption font:[UIFont systemFontOfSize:14 weight:UIFontWeightMedium] color:UIColor.secondaryLabelColor];
    UIStackView *copy = PouraStoryStack(3);
    [copy addArrangedSubview:titleLabel];
    if (caption.length) {
        [copy addArrangedSubview:captionLabel];
    }

    UIStackView *head = [[UIStackView alloc] initWithArrangedSubviews:@[numberLabel, copy]];
    head.translatesAutoresizingMaskIntoConstraints = NO;
    head.axis = UILayoutConstraintAxisHorizontal;
    head.spacing = 12;
    head.alignment = UIStackViewAlignmentTop;

    UIStackView *stack = PouraStoryStack(18);
    [stack addArrangedSubview:head];
    [stack addArrangedSubview:content];
    [panel addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [stack.topAnchor constraintEqualToAnchor:panel.topAnchor constant:20],
        [stack.leadingAnchor constraintEqualToAnchor:panel.leadingAnchor constant:18],
        [stack.trailingAnchor constraintEqualToAnchor:panel.trailingAnchor constant:-18],
        [stack.bottomAnchor constraintEqualToAnchor:panel.bottomAnchor constant:-20]
    ]];
    return panel;
}

- (UIView *)beanPairedFieldsWithLeft:(UIView *)left right:(UIView *)right {
    UIStackView *row = [[UIStackView alloc] initWithArrangedSubviews:@[left, right]];
    row.translatesAutoresizingMaskIntoConstraints = NO;
    row.axis = UILayoutConstraintAxisHorizontal;
    row.spacing = 12;
    row.distribution = UIStackViewDistributionFillEqually;
    return row;
}

- (UIView *)beanInputTileWithTitle:(NSString *)title pouraField:(UITextField *)field pouraSymbol:(NSString *)symbol {
    UIView *tile = [[UIView alloc] init];
    tile.translatesAutoresizingMaskIntoConstraints = NO;
    tile.backgroundColor = [self beanStudioTint];
    tile.layer.cornerRadius = 18;
    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:symbol]];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.tintColor = [PouraTheme pouraCoffeeBrown];
    UILabel *label = [PouraTheme pouraLabelWithText:title font:[UIFont systemFontOfSize:12 weight:UIFontWeightBold] color:UIColor.secondaryLabelColor];
    UIStackView *top = [[UIStackView alloc] initWithArrangedSubviews:@[icon, label]];
    top.translatesAutoresizingMaskIntoConstraints = NO;
    top.axis = UILayoutConstraintAxisHorizontal;
    top.spacing = 8;
    top.alignment = UIStackViewAlignmentCenter;
    UIStackView *stack = PouraStoryStack(8);
    [stack addArrangedSubview:top];
    [stack addArrangedSubview:field];
    [tile addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [icon.widthAnchor constraintEqualToConstant:18],
        [icon.heightAnchor constraintEqualToConstant:18],
        [stack.topAnchor constraintEqualToAnchor:tile.topAnchor constant:14],
        [stack.leadingAnchor constraintEqualToAnchor:tile.leadingAnchor constant:14],
        [stack.trailingAnchor constraintEqualToAnchor:tile.trailingAnchor constant:-14],
        [stack.bottomAnchor constraintEqualToAnchor:tile.bottomAnchor constant:-14]
    ]];
    return tile;
}

- (UIView *)beanIdentityPanel {
    UIStackView *stack = PouraStoryStack(12);
    [stack addArrangedSubview:[self beanInputTileWithTitle:@"Bean Name" pouraField:_nameField pouraSymbol:@"tag.fill"]];
    [stack addArrangedSubview:_media.opticalClarity];
    [stack addArrangedSubview:[self beanPairedFieldsWithLeft:[self beanInputTileWithTitle:@"Origin" pouraField:_originField pouraSymbol:@"mappin.and.ellipse"] right:[self beanInputTileWithTitle:@"Process" pouraField:_processField pouraSymbol:@"sparkles"]]];
    return stack;
}

- (UIView *)beanRoastPanel {
    UIStackView *stack = PouraStoryStack(12);
    [stack addArrangedSubview:[self beanChoiceTileWithButton:_roastChoiceButton pouraTitle:@"Roast Level" pouraSymbol:@"flame.fill"]];
    [stack addArrangedSubview:[self beanPairedFieldsWithLeft:[self beanDateTileWithTitle:@"Roast Date" pouraPicker:_roastPicker pouraSymbol:@"calendar"] right:[self beanDateTileWithTitle:@"Opened Date" pouraPicker:_openedPicker pouraSymbol:@"shippingbox.fill"]]];
    return stack;
}

- (UIView *)beanChoiceTileWithButton:(UIButton *)button pouraTitle:(NSString *)title pouraSymbol:(NSString *)symbol {
    UIView *tile = [[UIView alloc] init];
    tile.translatesAutoresizingMaskIntoConstraints = NO;
    tile.backgroundColor = [self beanStudioTint];
    tile.layer.cornerRadius = 22;
    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:symbol]];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.tintColor = [PouraTheme pouraCoffeeBrown];
    UILabel *label = [PouraTheme pouraLabelWithText:title font:[UIFont systemFontOfSize:12 weight:UIFontWeightBold] color:UIColor.secondaryLabelColor];
    UIStackView *top = [[UIStackView alloc] initWithArrangedSubviews:@[icon, label]];
    top.translatesAutoresizingMaskIntoConstraints = NO;
    top.axis = UILayoutConstraintAxisHorizontal;
    top.spacing = 8;
    top.alignment = UIStackViewAlignmentCenter;
    [tile addSubview:top];
    NSString *valueText = [button attributedTitleForState:UIControlStateNormal].string;
    UIColor *valueColor = [valueText hasPrefix:@"Choose"] ? UIColor.secondaryLabelColor : UIColor.labelColor;
    UILabel *valueLabel = [PouraTheme pouraLabelWithText:valueText font:[UIFont systemFontOfSize:18 weight:UIFontWeightSemibold] color:valueColor];
    valueLabel.tag = PouraBeanRoastChoiceValueTag;
    UIImageView *chevron = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"chevron.right"]];
    chevron.translatesAutoresizingMaskIntoConstraints = NO;
    chevron.tintColor = [PouraTheme pouraCoffeeBrown];
    UIStackView *valueRow = [[UIStackView alloc] initWithArrangedSubviews:@[valueLabel, chevron]];
    valueRow.translatesAutoresizingMaskIntoConstraints = NO;
    valueRow.axis = UILayoutConstraintAxisHorizontal;
    valueRow.spacing = 10;
    valueRow.alignment = UIStackViewAlignmentCenter;
    valueRow.userInteractionEnabled = NO;
    [tile addSubview:valueRow];
    button.backgroundColor = UIColor.clearColor;
    button.tintColor = UIColor.clearColor;
    [button setAttributedTitle:nil forState:UIControlStateNormal];
    [button setImage:nil forState:UIControlStateNormal];
    [tile addSubview:button];
    [NSLayoutConstraint activateConstraints:@[
        [tile.heightAnchor constraintGreaterThanOrEqualToConstant:108],
        [icon.widthAnchor constraintEqualToConstant:20],
        [icon.heightAnchor constraintEqualToConstant:20],
        [top.topAnchor constraintEqualToAnchor:tile.topAnchor constant:17],
        [top.leadingAnchor constraintEqualToAnchor:tile.leadingAnchor constant:18],
        [top.trailingAnchor constraintLessThanOrEqualToAnchor:tile.trailingAnchor constant:-18],
        [valueRow.topAnchor constraintEqualToAnchor:top.bottomAnchor constant:16],
        [valueRow.leadingAnchor constraintEqualToAnchor:tile.leadingAnchor constant:18],
        [valueRow.trailingAnchor constraintEqualToAnchor:tile.trailingAnchor constant:-18],
        [valueRow.bottomAnchor constraintLessThanOrEqualToAnchor:tile.bottomAnchor constant:-18],
        [chevron.widthAnchor constraintEqualToConstant:14],
        [chevron.heightAnchor constraintEqualToConstant:18],
        [button.topAnchor constraintEqualToAnchor:tile.topAnchor],
        [button.leadingAnchor constraintEqualToAnchor:tile.leadingAnchor],
        [button.trailingAnchor constraintEqualToAnchor:tile.trailingAnchor],
        [button.bottomAnchor constraintEqualToAnchor:tile.bottomAnchor]
    ]];
    return tile;
}

- (UIButton *)beanChoiceButtonWithTitle:(NSString *)title pouraCaption:(NSString *)caption {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
    button.translatesAutoresizingMaskIntoConstraints = NO;
    button.backgroundColor = [UIColor colorWithWhite:1 alpha:0.0];
    button.contentHorizontalAlignment = UIControlContentHorizontalAlignmentLeft;
    button.contentEdgeInsets = UIEdgeInsetsMake(8, 8, 8, 8);
    button.tintColor = UIColor.clearColor;
    button.titleLabel.numberOfLines = 1;
    [button setAttributedTitle:[self beanChoiceTitle:title pouraCaption:caption] forState:UIControlStateNormal];
    [button.heightAnchor constraintGreaterThanOrEqualToConstant:48].active = YES;
    return button;
}

- (NSAttributedString *)beanChoiceTitle:(NSString *)title pouraCaption:(NSString *)caption {
    NSString *value = title.length ? title : @"Choose";
    NSMutableAttributedString *attributed = [[NSMutableAttributedString alloc] initWithString:value];
    UIColor *color = [value hasPrefix:@"Choose"] ? UIColor.secondaryLabelColor : UIColor.labelColor;
    [attributed addAttributes:@{NSFontAttributeName: [UIFont systemFontOfSize:18 weight:UIFontWeightSemibold], NSForegroundColorAttributeName: color} range:NSMakeRange(0, value.length)];
    return attributed;
}

- (UIView *)beanDateTileWithTitle:(NSString *)title pouraPicker:(UIDatePicker *)picker pouraSymbol:(NSString *)symbol {
    UIView *tile = [[UIView alloc] init];
    tile.translatesAutoresizingMaskIntoConstraints = NO;
    tile.backgroundColor = [self beanStudioTint];
    tile.layer.cornerRadius = 18;
    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:symbol]];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.tintColor = [PouraTheme pouraCoffeeBrown];
    UILabel *label = [PouraTheme pouraLabelWithText:title font:[UIFont systemFontOfSize:12 weight:UIFontWeightBold] color:UIColor.secondaryLabelColor];
    UIStackView *top = [[UIStackView alloc] initWithArrangedSubviews:@[icon, label]];
    top.translatesAutoresizingMaskIntoConstraints = NO;
    top.axis = UILayoutConstraintAxisHorizontal;
    top.spacing = 8;
    top.alignment = UIStackViewAlignmentCenter;
    UIStackView *stack = PouraStoryStack(10);
    [stack addArrangedSubview:top];
    [stack addArrangedSubview:picker];
    [tile addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [tile.heightAnchor constraintGreaterThanOrEqualToConstant:104],
        [icon.widthAnchor constraintEqualToConstant:18],
        [icon.heightAnchor constraintEqualToConstant:18],
        [stack.topAnchor constraintEqualToAnchor:tile.topAnchor constant:14],
        [stack.leadingAnchor constraintEqualToAnchor:tile.leadingAnchor constant:14],
        [stack.trailingAnchor constraintLessThanOrEqualToAnchor:tile.trailingAnchor constant:-14],
        [stack.bottomAnchor constraintEqualToAnchor:tile.bottomAnchor constant:-14]
    ]];
    return tile;
}

- (UIView *)beanTastePanel {
    UIStackView *stack = PouraStoryStack(12);
    [stack addArrangedSubview:[self beanInputTileWithTitle:@"Official Flavor Notes" pouraField:_officialField pouraSymbol:@"tag.fill"]];
    [stack addArrangedSubview:[self beanInputTileWithTitle:@"Your Notes" pouraField:_notesField pouraSymbol:@"square.and.pencil"]];
    [stack addArrangedSubview:[self beanInputTileWithTitle:@"Remaining" pouraField:_gramsField pouraSymbol:@"gauge"]];
    [stack addArrangedSubview:[self beanRatingTile]];
    return stack;
}

- (UIView *)beanRatingTile {
    UIView *tile = [[UIView alloc] init];
    tile.translatesAutoresizingMaskIntoConstraints = NO;
    tile.backgroundColor = [self beanStudioTint];
    tile.layer.cornerRadius = 18;
    [tile addSubview:_ratingView];
    [NSLayoutConstraint activateConstraints:@[
        [tile.heightAnchor constraintGreaterThanOrEqualToConstant:96],
        [_ratingView.topAnchor constraintEqualToAnchor:tile.topAnchor constant:16],
        [_ratingView.leadingAnchor constraintEqualToAnchor:tile.leadingAnchor constant:18],
        [_ratingView.trailingAnchor constraintEqualToAnchor:tile.trailingAnchor constant:-18],
        [_ratingView.bottomAnchor constraintEqualToAnchor:tile.bottomAnchor constant:-16]
    ]];
    return tile;
}

- (UIView *)titled:(NSString *)title view:(UIView *)view {
    UILabel *label = [PouraTheme pouraLabelWithText:title font:[PouraTheme pouraCaptionFont] color:UIColor.secondaryLabelColor];
    UIStackView *stack = [[UIStackView alloc] initWithArrangedSubviews:@[label, view]];
    stack.axis = UILayoutConstraintAxisVertical; stack.spacing = 4;
    return stack;
}

- (void)chooseRoast {
    PouraPresentPouraChoices(self, @"Roast Level", PouraRoastLevels(), ^(NSString *item) {
        self->_roastLevelField.text = item;
        UIView *tile = self->_roastChoiceButton.superview;
        UILabel *valueLabel = (UILabel *)[tile viewWithTag:PouraBeanRoastChoiceValueTag];
        valueLabel.text = item;
        valueLabel.textColor = UIColor.labelColor;
    });
}

- (void)shelveBean {
    if (![self validateBeanForm]) {
        return;
    }
    if (![_media catchCupFit]) return;
    if (_isNew && !_bean.managedObjectContext) {
        _bean = [[PouraBeanCellar sharedCellar] beginBeanCard];
    }
    _bean.name = [self beanTrimmedText:_nameField.text]; _bean.origin = [self beanTrimmedText:_originField.text]; _bean.process = [self beanTrimmedText:_processField.text]; _bean.roastLevel = [self beanTrimmedText:_roastLevelField.text];
    _bean.roastDate = _roastPicker.date; _bean.openedDate = _openedPicker.date; _bean.officialFlavorNotes = [self beanTrimmedText:_officialField.text]; _bean.userNotes = [self beanTrimmedText:_notesField.text];
    _bean.remainingGrams = [PouraCraftFormKit pouraDoseNumberFromText:[self beanTrimmedText:_gramsField.text]]; _bean.rating = PouraTasteScore(_ratingView.pouraTasteValue);
    BOOL saved = [_media recipeVersion:_bean recipeRevision:^{
        [[PouraBeanCellar sharedCellar] shelveBean:self->_bean];
    }];
    if (!saved) return;
    [self.navigationController popViewControllerAnimated:YES];
}

- (BOOL)validateBeanForm {
    NSString *name = [self beanTrimmedText:_nameField.text];
    if (name.length == 0) {
        [self showBeanValidationMessage:@"Please name this Coffee Bean." focus:_nameField];
        return NO;
    }
    if (name.length > 60) {
        [self showBeanValidationMessage:@"Bean name is too long." focus:_nameField];
        return NO;
    }
    NSString *roastLevel = [self beanTrimmedText:_roastLevelField.text];
    if (roastLevel.length && ![PouraRoastLevels() containsObject:roastLevel]) {
        [self showBeanValidationMessage:@"Please choose a valid roast level." focus:nil];
        return NO;
    }
    NSString *remainingText = [self beanTrimmedText:_gramsField.text];
    NSDecimalNumber *remaining = [PouraCraftFormKit pouraDoseNumberFromText:remainingText];
    if (remainingText.length && !remaining) {
        [self showBeanValidationMessage:@"Remaining grams needs to be a valid number." focus:_gramsField];
        return NO;
    }
    if (remaining && remaining.doubleValue < 0) {
        [self showBeanValidationMessage:@"Remaining grams cannot be negative." focus:_gramsField];
        return NO;
    }
    if ([_openedPicker.date compare:_roastPicker.date] == NSOrderedAscending) {
        [self showBeanValidationMessage:@"Opened Date cannot be earlier than Roast Date." focus:nil];
        return NO;
    }
    NSDate *tomorrow = [NSDate.date dateByAddingTimeInterval:24 * 60 * 60];
    if ([_roastPicker.date compare:tomorrow] == NSOrderedDescending || [_openedPicker.date compare:tomorrow] == NSOrderedDescending) {
        [self showBeanValidationMessage:@"Dates cannot be in the future." focus:nil];
        return NO;
    }
    return YES;
}

- (NSString *)beanTrimmedText:(NSString *)text {
    return [text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet] ?: @"";
}

- (void)showBeanValidationMessage:(NSString *)message focus:(UITextField *)field {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Check Bean" message:message preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:^(__unused UIAlertAction *action) {
        [field becomeFirstResponder];
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [_media crispFinish];
}

@end

@implementation PouraBrewDraftController {
    pourRhythmSketch *_media;
    BrewTry *_brew; CoffeeBean *_selectedBean; NSArray<CoffeeBean *> *_beans;
    UITextField *_beanField; UITextField *_methodField; UITextField *_doseField; UITextField *_waterField; UITextField *_tempField; UITextField *_grinderField; UITextField *_timeField; UITextField *_adjustField; UITextField *_tasteField; UITextField *_nextField; UITextField *_tagsField;
    UIButton *_beanButton; UIButton *_methodButton;
    PouraTasteDotsView *_acidity; PouraTasteDotsView *_sweetness; PouraTasteDotsView *_bitterness; PouraTasteDotsView *_body; PouraTasteDotsView *_clarity; PouraTasteDotsView *_finish; PouraTasteDotsView *_rating;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    _media = [[pourRhythmSketch alloc] brewRatio:self duplicateSample:nil roastDegree:YES mapleSap:NO];
    self.title = @"New Brew Try";
    self.view.backgroundColor = [PouraTheme pouraCanvasColor];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"Save" style:UIBarButtonItemStyleDone target:self action:@selector(sealBrewTry)];
    self.navigationItem.rightBarButtonItem.tintColor = [PouraTheme pouraCoffeeBrown];
    _beans = [PouraBeanCellar sharedCellar].allShelfBeans; _selectedBean = _beans.firstObject;
    UIScrollView *scroll = [UIScrollView new]; scroll.translatesAutoresizingMaskIntoConstraints = NO;
    scroll.keyboardDismissMode = UIScrollViewKeyboardDismissModeInteractive;
    UITapGestureRecognizer *dismissTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(dismissBrewKeyboard)];
    dismissTap.cancelsTouchesInView = NO;
    [scroll addGestureRecognizer:dismissTap];
    UIStackView *stack = PouraStoryStack(20);
    [self.view addSubview:scroll]; [scroll addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [scroll.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor], [scroll.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor], [scroll.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor], [scroll.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [stack.topAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.topAnchor constant:20], [stack.leadingAnchor constraintEqualToAnchor:scroll.frameLayoutGuide.leadingAnchor constant:20], [stack.trailingAnchor constraintEqualToAnchor:scroll.frameLayoutGuide.trailingAnchor constant:-20], [stack.bottomAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.bottomAnchor constant:-30]
    ]];
    _beanField = [PouraCraftFormKit pouraFieldWithHint:@"Coffee Bean" keyboard:UIKeyboardTypeDefault]; _beanField.text = _selectedBean.name; _beanField.enabled = NO; _beanField.hidden = YES;
    _methodField = [PouraCraftFormKit pouraFieldWithHint:@"Brew Method" keyboard:UIKeyboardTypeDefault]; _methodField.text = @"V60"; _methodField.enabled = NO; _methodField.hidden = YES;
    _beanButton = [self brewChoiceButtonWithTitle:_selectedBean.name ?: @"Choose Coffee Bean" pouraSubtitle:@"Coffee Bean" pouraSymbol:@"leaf"];
    [_beanButton addTarget:self action:@selector(chooseBean) forControlEvents:UIControlEventTouchUpInside];
    _methodButton = [self brewChoiceButtonWithTitle:@"V60" pouraSubtitle:@"Brew Method" pouraSymbol:@"cup.and.saucer"];
    [_methodButton addTarget:self action:@selector(chooseMethod) forControlEvents:UIControlEventTouchUpInside];
    _doseField = [PouraCraftFormKit pouraFieldWithHint:@"15.0" keyboard:UIKeyboardTypeDecimalPad];
    _waterField = [PouraCraftFormKit pouraFieldWithHint:@"240" keyboard:UIKeyboardTypeDecimalPad];
    _tempField = [PouraCraftFormKit pouraFieldWithHint:@"92" keyboard:UIKeyboardTypeDecimalPad];
    _grinderField = [PouraCraftFormKit pouraFieldWithHint:@"Medium fine" keyboard:UIKeyboardTypeDefault];
    _timeField = [PouraCraftFormKit pouraFieldWithHint:@"180" keyboard:UIKeyboardTypeNumberPad];
    _adjustField = [PouraCraftFormKit pouraFieldWithHint:@"What did you adjust?" keyboard:UIKeyboardTypeDefault];
    _tasteField = [PouraCraftFormKit pouraFieldWithHint:@"How did it taste?" keyboard:UIKeyboardTypeDefault];
    _nextField = [PouraCraftFormKit pouraFieldWithHint:@"What would you change next time?" keyboard:UIKeyboardTypeDefault];
    _tagsField = [PouraCraftFormKit pouraFieldWithHint:@"Flavor Tags, comma separated" keyboard:UIKeyboardTypeDefault];
    _acidity = [[PouraTasteDotsView alloc] initWithTasteTitle:@"Acidity"]; _sweetness = [[PouraTasteDotsView alloc] initWithTasteTitle:@"Sweetness"]; _bitterness = [[PouraTasteDotsView alloc] initWithTasteTitle:@"Bitterness"]; _body = [[PouraTasteDotsView alloc] initWithTasteTitle:@"Body"]; _clarity = [[PouraTasteDotsView alloc] initWithTasteTitle:@"Clarity"]; _finish = [[PouraTasteDotsView alloc] initWithTasteTitle:@"Finish"]; _rating = [[PouraTasteDotsView alloc] initWithTasteTitle:@"Rating"];
    for (UITextField *field in @[_doseField, _waterField, _tempField, _timeField]) {
        [self prepareHeroNumberField:field];
    }
    [self prepareSoftTextField:_grinderField];
    for (UITextField *field in @[_adjustField, _tasteField, _nextField, _tagsField]) {
        [self prepareNoteField:field];
    }

    [stack addArrangedSubview:[self brewStudioHero]];
    [stack addArrangedSubview:[self brewSelectorPanel]];
    [stack addArrangedSubview:[self brewRecipePanel]];
    [stack addArrangedSubview:[self brewNotebookPanel]];
    [stack addArrangedSubview:[self brewTastePanel]];
}

- (void)dismissBrewKeyboard {
    [self.view endEditing:YES];
}

- (void)prepareHeroNumberField:(UITextField *)field {
    field.backgroundColor = UIColor.clearColor;
    field.textAlignment = NSTextAlignmentLeft;
    field.font = [UIFont systemFontOfSize:34 weight:UIFontWeightBold];
    field.textColor = UIColor.labelColor;
    field.leftView = nil;
    field.leftViewMode = UITextFieldViewModeNever;
    field.clearButtonMode = UITextFieldViewModeNever;
}

- (void)prepareSoftTextField:(UITextField *)field {
    field.backgroundColor = UIColor.clearColor;
    field.font = [UIFont systemFontOfSize:18 weight:UIFontWeightSemibold];
    field.leftView = nil;
    field.leftViewMode = UITextFieldViewModeNever;
    field.clearButtonMode = UITextFieldViewModeNever;
}

- (void)prepareNoteField:(UITextField *)field {
    field.backgroundColor = [UIColor colorWithWhite:1 alpha:0.0];
    field.layer.cornerRadius = 0;
    field.font = [UIFont systemFontOfSize:16 weight:UIFontWeightMedium];
}

- (UIColor *)brewPanelTint {
    return [UIColor colorWithDynamicProvider:^UIColor *(UITraitCollection *traitCollection) {
        if (traitCollection.userInterfaceStyle == UIUserInterfaceStyleDark) {
            return [UIColor colorWithRed:0.19 green:0.16 blue:0.13 alpha:1.0];
        }
        return [UIColor colorWithRed:0.99 green:0.955 blue:0.89 alpha:1.0];
    }];
}

- (UIView *)brewStudioHero {
    UIView *card = [[UIView alloc] init];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    card.backgroundColor = [PouraTheme pouraCoffeeBrown];
    card.layer.cornerRadius = 28;
    card.layer.shadowColor = [PouraTheme pouraCoffeeBrown].CGColor;
    card.layer.shadowOpacity = 0.24;
    card.layer.shadowRadius = 24;
    card.layer.shadowOffset = CGSizeMake(0, 16);

    UIView *halo = [[UIView alloc] init];
    halo.translatesAutoresizingMaskIntoConstraints = NO;
    halo.backgroundColor = [UIColor colorWithWhite:1 alpha:0.12];
    halo.layer.cornerRadius = 44;

    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"cup.and.saucer.fill"]];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.tintColor = UIColor.whiteColor;
    icon.contentMode = UIViewContentModeScaleAspectFit;

    [halo addSubview:icon];
    UILabel *eyebrow = [PouraTheme pouraLabelWithText:@"BREW TRY" font:[UIFont systemFontOfSize:12 weight:UIFontWeightBold] color:[UIColor colorWithWhite:1 alpha:0.72]];
    UILabel *title = [PouraTheme pouraLabelWithText:@"Shape this cup" font:[UIFont systemFontOfSize:34 weight:UIFontWeightBold] color:UIColor.whiteColor];
    UILabel *body = [PouraTheme pouraLabelWithText:@"Capture the recipe, the taste, and the next move while the cup is still fresh." font:[UIFont systemFontOfSize:16 weight:UIFontWeightMedium] color:[UIColor colorWithWhite:1 alpha:0.78]];
    UIStackView *copy = PouraStoryStack(6);
    [copy addArrangedSubview:eyebrow];
    [copy addArrangedSubview:title];
    [copy addArrangedSubview:body];

    UILabel *chip = [PouraTheme pouraLabelWithText:@"Brew your own taste." font:[UIFont systemFontOfSize:13 weight:UIFontWeightBold] color:UIColor.whiteColor];
    chip.textAlignment = NSTextAlignmentCenter;
    chip.backgroundColor = [UIColor colorWithWhite:1 alpha:0.14];
    chip.layer.cornerRadius = 15;
    chip.layer.masksToBounds = YES;
    [chip.heightAnchor constraintEqualToConstant:30].active = YES;

    UIStackView *left = PouraStoryStack(16);
    [left addArrangedSubview:copy];
    [left addArrangedSubview:chip];
    UIStackView *row = [[UIStackView alloc] initWithArrangedSubviews:@[left, halo]];
    row.translatesAutoresizingMaskIntoConstraints = NO;
    row.axis = UILayoutConstraintAxisHorizontal;
    row.spacing = 18;
    row.alignment = UIStackViewAlignmentCenter;
    [card addSubview:row];
    [NSLayoutConstraint activateConstraints:@[
        [row.topAnchor constraintEqualToAnchor:card.topAnchor constant:24],
        [row.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:22],
        [row.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-22],
        [row.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-24],
        [halo.widthAnchor constraintEqualToConstant:88],
        [halo.heightAnchor constraintEqualToConstant:88],
        [icon.centerXAnchor constraintEqualToAnchor:halo.centerXAnchor],
        [icon.centerYAnchor constraintEqualToAnchor:halo.centerYAnchor],
        [icon.widthAnchor constraintEqualToConstant:40],
        [icon.heightAnchor constraintEqualToConstant:40]
    ]];
    return card;
}

- (UIView *)brewPanelWithNumber:(NSString *)number pouraTitle:(NSString *)title pouraCaption:(NSString *)caption pouraContent:(UIView *)content {
    UIView *panel = [[UIView alloc] init];
    panel.translatesAutoresizingMaskIntoConstraints = NO;
    panel.backgroundColor = [PouraTheme pouraCardColor];
    panel.layer.cornerRadius = 26;
    panel.layer.shadowColor = UIColor.blackColor.CGColor;
    panel.layer.shadowOpacity = 0.08;
    panel.layer.shadowRadius = 20;
    panel.layer.shadowOffset = CGSizeMake(0, 12);

    UILabel *numberLabel = [PouraTheme pouraLabelWithText:number font:[UIFont systemFontOfSize:13 weight:UIFontWeightBold] color:[PouraTheme pouraCoffeeBrown]];
    numberLabel.textAlignment = NSTextAlignmentCenter;
    numberLabel.backgroundColor = [PouraTheme pouraCoffeeWashColor];
    numberLabel.layer.cornerRadius = 15;
    numberLabel.layer.masksToBounds = YES;
    [numberLabel.widthAnchor constraintEqualToConstant:36].active = YES;
    [numberLabel.heightAnchor constraintEqualToConstant:30].active = YES;

    UILabel *titleLabel = [PouraTheme pouraLabelWithText:title font:[UIFont systemFontOfSize:24 weight:UIFontWeightBold] color:UIColor.labelColor];
    UILabel *captionLabel = [PouraTheme pouraLabelWithText:caption font:[UIFont systemFontOfSize:14 weight:UIFontWeightMedium] color:UIColor.secondaryLabelColor];
    UIStackView *copy = PouraStoryStack(3);
    [copy addArrangedSubview:titleLabel];
    if (caption.length) {
        [copy addArrangedSubview:captionLabel];
    }
    UIStackView *head = [[UIStackView alloc] initWithArrangedSubviews:@[numberLabel, copy]];
    head.translatesAutoresizingMaskIntoConstraints = NO;
    head.axis = UILayoutConstraintAxisHorizontal;
    head.spacing = 12;
    head.alignment = UIStackViewAlignmentTop;

    UIStackView *stack = PouraStoryStack(18);
    [stack addArrangedSubview:head];
    [stack addArrangedSubview:content];
    [panel addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [stack.topAnchor constraintEqualToAnchor:panel.topAnchor constant:20],
        [stack.leadingAnchor constraintEqualToAnchor:panel.leadingAnchor constant:18],
        [stack.trailingAnchor constraintEqualToAnchor:panel.trailingAnchor constant:-18],
        [stack.bottomAnchor constraintEqualToAnchor:panel.bottomAnchor constant:-20]
    ]];
    return panel;
}

- (UIView *)brewSelectorPanel {
    UIStackView *content = PouraStoryStack(12);
    [content addArrangedSubview:_beanField];
    [content addArrangedSubview:_methodField];
    [content addArrangedSubview:[self brewSelectionCardWithButton:_beanButton pouraTitle:@"Bean" pouraSymbol:@"leaf.fill"]];
    [content addArrangedSubview:[self brewSelectionCardWithButton:_methodButton pouraTitle:@"Brewer" pouraSymbol:@"cup.and.saucer.fill"]];
    return [self brewPanelWithNumber:@"01" pouraTitle:@"Set the stage" pouraCaption:@"Start with the bean and the brewer." pouraContent:content];
}

- (UIView *)brewSelectionCardWithButton:(UIButton *)button pouraTitle:(NSString *)title pouraSymbol:(NSString *)symbol {
    UIView *wrap = [[UIView alloc] init];
    wrap.translatesAutoresizingMaskIntoConstraints = NO;
    wrap.backgroundColor = [self brewPanelTint];
    wrap.layer.cornerRadius = 20;
    UIImageSymbolConfiguration *config = [UIImageSymbolConfiguration configurationWithPointSize:20 weight:UIImageSymbolWeightSemibold];
    UIImageView *icon = [[UIImageView alloc] initWithImage:[[UIImage systemImageNamed:symbol] imageWithConfiguration:config]];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.tintColor = [PouraTheme pouraCoffeeBrown];
    icon.contentMode = UIViewContentModeScaleAspectFit;
    UILabel *label = [PouraTheme pouraLabelWithText:title font:[UIFont systemFontOfSize:12 weight:UIFontWeightBold] color:UIColor.secondaryLabelColor];
    UIStackView *top = [[UIStackView alloc] initWithArrangedSubviews:@[icon, label]];
    top.translatesAutoresizingMaskIntoConstraints = NO;
    top.axis = UILayoutConstraintAxisHorizontal;
    top.spacing = 9;
    top.alignment = UIStackViewAlignmentCenter;

    NSString *rawTitle = [button attributedTitleForState:UIControlStateNormal].string ?: @"Choose";
    NSArray<NSString *> *parts = [rawTitle componentsSeparatedByString:@"\n"];
    NSString *valueText = parts.lastObject ?: rawTitle;
    UILabel *valueLabel = [PouraTheme pouraLabelWithText:valueText font:[UIFont systemFontOfSize:20 weight:UIFontWeightSemibold] color:UIColor.labelColor];
    valueLabel.tag = PouraBrewStageChoiceValueTag;
    valueLabel.numberOfLines = 1;
    valueLabel.adjustsFontSizeToFitWidth = YES;
    valueLabel.minimumScaleFactor = 0.82;
    UIImageView *chevron = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"chevron.right"]];
    chevron.translatesAutoresizingMaskIntoConstraints = NO;
    chevron.tintColor = [PouraTheme pouraCoffeeBrown];
    chevron.contentMode = UIViewContentModeScaleAspectFit;
    UIStackView *valueRow = [[UIStackView alloc] initWithArrangedSubviews:@[valueLabel, chevron]];
    valueRow.translatesAutoresizingMaskIntoConstraints = NO;
    valueRow.axis = UILayoutConstraintAxisHorizontal;
    valueRow.spacing = 10;
    valueRow.alignment = UIStackViewAlignmentCenter;
    valueRow.userInteractionEnabled = NO;

    [wrap addSubview:top];
    [wrap addSubview:valueRow];
    button.backgroundColor = UIColor.clearColor;
    button.tintColor = UIColor.clearColor;
    [button setAttributedTitle:nil forState:UIControlStateNormal];
    [button setImage:nil forState:UIControlStateNormal];
    [wrap addSubview:button];
    [NSLayoutConstraint activateConstraints:@[
        [wrap.heightAnchor constraintGreaterThanOrEqualToConstant:98],
        [icon.widthAnchor constraintEqualToConstant:22],
        [icon.heightAnchor constraintEqualToConstant:22],
        [valueLabel.widthAnchor constraintLessThanOrEqualToAnchor:valueRow.widthAnchor constant:-24],
        [top.topAnchor constraintEqualToAnchor:wrap.topAnchor constant:18],
        [top.leadingAnchor constraintEqualToAnchor:wrap.leadingAnchor constant:18],
        [top.trailingAnchor constraintLessThanOrEqualToAnchor:wrap.trailingAnchor constant:-18],
        [valueRow.topAnchor constraintEqualToAnchor:top.bottomAnchor constant:11],
        [valueRow.leadingAnchor constraintEqualToAnchor:wrap.leadingAnchor constant:18],
        [valueRow.trailingAnchor constraintEqualToAnchor:wrap.trailingAnchor constant:-18],
        [valueRow.bottomAnchor constraintLessThanOrEqualToAnchor:wrap.bottomAnchor constant:-18],
        [chevron.widthAnchor constraintEqualToConstant:14],
        [chevron.heightAnchor constraintEqualToConstant:18],
        [button.topAnchor constraintEqualToAnchor:wrap.topAnchor],
        [button.leadingAnchor constraintEqualToAnchor:wrap.leadingAnchor],
        [button.trailingAnchor constraintEqualToAnchor:wrap.trailingAnchor],
        [button.bottomAnchor constraintEqualToAnchor:wrap.bottomAnchor]
    ]];
    return wrap;
}

- (UIView *)brewRecipePanel {
    UIStackView *grid = PouraStoryStack(12);
    [grid addArrangedSubview:[self pairedFieldsWithLeft:[self brewMetricTileWithTitle:@"Dose" pouraField:_doseField pouraUnit:@"g" pouraSymbol:@"gauge"] right:[self brewMetricTileWithTitle:@"Water" pouraField:_waterField pouraUnit:@"g" pouraSymbol:@"drop.fill"]]];
    [grid addArrangedSubview:[self pairedFieldsWithLeft:[self brewMetricTileWithTitle:@"Temp" pouraField:_tempField pouraUnit:@"C" pouraSymbol:@"thermometer"] right:[self brewMetricTileWithTitle:@"Time" pouraField:_timeField pouraUnit:@"s" pouraSymbol:@"timer"]]];
    [grid addArrangedSubview:[self brewWideInputTileWithTitle:@"Grinder Setting" pouraField:_grinderField pouraSymbol:@"gearshape.fill"]];
    return [self brewPanelWithNumber:@"02" pouraTitle:@"Dial the recipe" pouraCaption:@"The small numbers that change everything." pouraContent:grid];
}

- (UIView *)brewNotebookPanel {
    UIStackView *notes = PouraStoryStack(12);
    [notes addArrangedSubview:[self brewWideInputTileWithTitle:@"What did you adjust?" pouraField:_adjustField pouraSymbol:@"slider.horizontal.3"]];
    [notes addArrangedSubview:[self brewWideInputTileWithTitle:@"How did it taste?" pouraField:_tasteField pouraSymbol:@"text.bubble.fill"]];
    [notes addArrangedSubview:_media.aromaPersistence];
    [notes addArrangedSubview:_media.opticalClarity];
    [notes addArrangedSubview:[self brewWideInputTileWithTitle:@"What would you change next time?" pouraField:_nextField pouraSymbol:@"arrow.triangle.2.circlepath"]];
    [notes addArrangedSubview:[self brewWideInputTileWithTitle:@"Flavor Tags" pouraField:_tagsField pouraSymbol:@"tag.fill"]];
    return [self brewPanelWithNumber:@"03" pouraTitle:@"Leave a trail" pouraCaption:@"Write the clue your next brew will need." pouraContent:notes];
}

- (UIView *)brewTastePanel {
    UIStackView *taste = PouraStoryStack(15);
    for (UIView *view in @[_acidity, _sweetness, _bitterness, _body, _clarity, _finish, _rating]) {
        UIView *row = [[UIView alloc] init];
        row.translatesAutoresizingMaskIntoConstraints = NO;
        row.backgroundColor = [self brewPanelTint];
        row.layer.cornerRadius = 18;
        [row addSubview:view];
        [NSLayoutConstraint activateConstraints:@[
            [view.topAnchor constraintEqualToAnchor:row.topAnchor constant:14],
            [view.leadingAnchor constraintEqualToAnchor:row.leadingAnchor constant:16],
            [view.trailingAnchor constraintLessThanOrEqualToAnchor:row.trailingAnchor constant:-16],
            [view.bottomAnchor constraintEqualToAnchor:row.bottomAnchor constant:-14]
        ]];
        [taste addArrangedSubview:row];
    }
    return [self brewPanelWithNumber:@"04" pouraTitle:@"Map the taste" pouraCaption:@"A quick sensory shape for this cup." pouraContent:taste];
}

- (UIButton *)brewChoiceButtonWithTitle:(NSString *)title pouraSubtitle:(NSString *)subtitle pouraSymbol:(NSString *)symbol {
    UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
    button.translatesAutoresizingMaskIntoConstraints = NO;
    button.backgroundColor = UIColor.clearColor;
    button.layer.cornerRadius = 0;
    button.contentHorizontalAlignment = UIControlContentHorizontalAlignmentLeft;
    button.contentEdgeInsets = UIEdgeInsetsMake(8, 8, 8, 8);
    button.titleLabel.numberOfLines = 2;
    button.tintColor = UIColor.clearColor;
    [button setAttributedTitle:[self brewChoiceTitleWithTitle:title pouraSubtitle:subtitle] forState:UIControlStateNormal];
    [button.heightAnchor constraintGreaterThanOrEqualToConstant:64].active = YES;
    return button;
}

- (NSAttributedString *)brewChoiceTitleWithTitle:(NSString *)title pouraSubtitle:(NSString *)subtitle {
    NSString *text = [NSString stringWithFormat:@"%@\n%@", subtitle, title ?: @"-"];
    NSMutableAttributedString *attributed = [[NSMutableAttributedString alloc] initWithString:text];
    [attributed addAttributes:@{NSFontAttributeName: [UIFont systemFontOfSize:12 weight:UIFontWeightBold], NSForegroundColorAttributeName: UIColor.secondaryLabelColor} range:NSMakeRange(0, subtitle.length)];
    [attributed addAttributes:@{NSFontAttributeName: [UIFont systemFontOfSize:18 weight:UIFontWeightSemibold], NSForegroundColorAttributeName: UIColor.labelColor} range:NSMakeRange(subtitle.length + 1, text.length - subtitle.length - 1)];
    return attributed;
}

- (UIView *)pairedFieldsWithLeft:(UIView *)left right:(UIView *)right {
    UIStackView *row = [[UIStackView alloc] initWithArrangedSubviews:@[left, right]];
    row.translatesAutoresizingMaskIntoConstraints = NO;
    row.axis = UILayoutConstraintAxisHorizontal;
    row.spacing = 12;
    row.distribution = UIStackViewDistributionFillEqually;
    return row;
}

- (UIView *)brewMetricTileWithTitle:(NSString *)title pouraField:(UITextField *)field pouraUnit:(NSString *)unit pouraSymbol:(NSString *)symbol {
    UIView *tile = [[UIView alloc] init];
    tile.translatesAutoresizingMaskIntoConstraints = NO;
    tile.backgroundColor = [self brewPanelTint];
    tile.layer.cornerRadius = 20;
    UIView *iconWell = [[UIView alloc] init];
    iconWell.translatesAutoresizingMaskIntoConstraints = NO;
    iconWell.backgroundColor = [PouraTheme pouraCoffeeWashColor];
    iconWell.layer.cornerRadius = 18;
    UIImageSymbolConfiguration *config = [UIImageSymbolConfiguration configurationWithPointSize:18 weight:UIImageSymbolWeightSemibold];
    UIImageView *icon = [[UIImageView alloc] initWithImage:[[UIImage systemImageNamed:symbol] imageWithConfiguration:config]];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.tintColor = [PouraTheme pouraCoffeeBrown];
    icon.contentMode = UIViewContentModeScaleAspectFit;
    [iconWell addSubview:icon];
    UILabel *label = [PouraTheme pouraLabelWithText:[title uppercaseString] font:[UIFont systemFontOfSize:11 weight:UIFontWeightBold] color:UIColor.secondaryLabelColor];
    UILabel *unitLabel = [PouraTheme pouraLabelWithText:unit font:[UIFont systemFontOfSize:13 weight:UIFontWeightBold] color:[PouraTheme pouraCoffeeBrown]];
    UIStackView *value = [[UIStackView alloc] initWithArrangedSubviews:@[field, unitLabel]];
    value.translatesAutoresizingMaskIntoConstraints = NO;
    value.axis = UILayoutConstraintAxisHorizontal;
    value.spacing = 4;
    value.alignment = UIStackViewAlignmentLastBaseline;
    UIStackView *stack = PouraStoryStack(9);
    [stack addArrangedSubview:iconWell];
    [stack addArrangedSubview:label];
    [stack addArrangedSubview:value];
    [tile addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [tile.heightAnchor constraintGreaterThanOrEqualToConstant:132],
        [iconWell.widthAnchor constraintEqualToConstant:36],
        [iconWell.heightAnchor constraintEqualToConstant:36],
        [icon.centerXAnchor constraintEqualToAnchor:iconWell.centerXAnchor],
        [icon.centerYAnchor constraintEqualToAnchor:iconWell.centerYAnchor],
        [icon.widthAnchor constraintEqualToConstant:20],
        [icon.heightAnchor constraintEqualToConstant:20],
        [stack.topAnchor constraintEqualToAnchor:tile.topAnchor constant:16],
        [stack.leadingAnchor constraintEqualToAnchor:tile.leadingAnchor constant:14],
        [stack.trailingAnchor constraintEqualToAnchor:tile.trailingAnchor constant:-14],
        [stack.bottomAnchor constraintEqualToAnchor:tile.bottomAnchor constant:-16]
    ]];
    return tile;
}

- (UIView *)brewWideInputTileWithTitle:(NSString *)title pouraField:(UITextField *)field pouraSymbol:(NSString *)symbol {
    UIView *tile = [[UIView alloc] init];
    tile.translatesAutoresizingMaskIntoConstraints = NO;
    tile.backgroundColor = [self brewPanelTint];
    tile.layer.cornerRadius = 18;
    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:symbol]];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.tintColor = [PouraTheme pouraCoffeeBrown];
    UILabel *label = [PouraTheme pouraLabelWithText:title font:[UIFont systemFontOfSize:12 weight:UIFontWeightBold] color:UIColor.secondaryLabelColor];
    UIStackView *top = [[UIStackView alloc] initWithArrangedSubviews:@[icon, label]];
    top.translatesAutoresizingMaskIntoConstraints = NO;
    top.axis = UILayoutConstraintAxisHorizontal;
    top.spacing = 8;
    top.alignment = UIStackViewAlignmentCenter;
    UIStackView *stack = PouraStoryStack(8);
    [stack addArrangedSubview:top];
    [stack addArrangedSubview:field];
    [tile addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [icon.widthAnchor constraintEqualToConstant:18],
        [icon.heightAnchor constraintEqualToConstant:18],
        [stack.topAnchor constraintEqualToAnchor:tile.topAnchor constant:13],
        [stack.leadingAnchor constraintEqualToAnchor:tile.leadingAnchor constant:14],
        [stack.trailingAnchor constraintEqualToAnchor:tile.trailingAnchor constant:-14],
        [stack.bottomAnchor constraintEqualToAnchor:tile.bottomAnchor constant:-13]
    ]];
    return tile;
}

- (UIView *)brewFieldTileWithTitle:(NSString *)title pouraField:(UITextField *)field pouraUnit:(NSString *)unit pouraSymbol:(NSString *)symbol {
    UILabel *label = [PouraTheme pouraLabelWithText:title font:[PouraTheme pouraCaptionFont] color:UIColor.secondaryLabelColor];
    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:symbol]];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.tintColor = [PouraTheme pouraCoffeeBrown];
    [icon.widthAnchor constraintEqualToConstant:18].active = YES;
    [icon.heightAnchor constraintEqualToConstant:18].active = YES;
    UIStackView *labelRow = [[UIStackView alloc] initWithArrangedSubviews:@[icon, label]];
    labelRow.translatesAutoresizingMaskIntoConstraints = NO;
    labelRow.axis = UILayoutConstraintAxisHorizontal;
    labelRow.spacing = 7;
    labelRow.alignment = UIStackViewAlignmentCenter;
    UILabel *unitLabel = [PouraTheme pouraLabelWithText:unit font:[UIFont systemFontOfSize:13 weight:UIFontWeightSemibold] color:UIColor.secondaryLabelColor];
    UIStackView *inputRow = [[UIStackView alloc] initWithArrangedSubviews:@[field, unitLabel]];
    inputRow.translatesAutoresizingMaskIntoConstraints = NO;
    inputRow.axis = UILayoutConstraintAxisHorizontal;
    inputRow.spacing = 8;
    inputRow.alignment = UIStackViewAlignmentCenter;
    UIStackView *stack = PouraStoryStack(8);
    [stack addArrangedSubview:labelRow];
    [stack addArrangedSubview:inputRow];
    UIView *tile = [[UIView alloc] init];
    tile.translatesAutoresizingMaskIntoConstraints = NO;
    [PouraTheme pouraStyleInsetTile:tile];
    [tile addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [stack.topAnchor constraintEqualToAnchor:tile.topAnchor constant:14],
        [stack.leadingAnchor constraintEqualToAnchor:tile.leadingAnchor constant:14],
        [stack.trailingAnchor constraintEqualToAnchor:tile.trailingAnchor constant:-14],
        [stack.bottomAnchor constraintEqualToAnchor:tile.bottomAnchor constant:-14]
    ]];
    return tile;
}

- (UIView *)brewFullFieldTileWithTitle:(NSString *)title pouraField:(UITextField *)field pouraSymbol:(NSString *)symbol {
    UILabel *label = [PouraTheme pouraLabelWithText:title font:[PouraTheme pouraCaptionFont] color:UIColor.secondaryLabelColor];
    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:symbol]];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.tintColor = [PouraTheme pouraCoffeeBrown];
    [icon.widthAnchor constraintEqualToConstant:18].active = YES;
    [icon.heightAnchor constraintEqualToConstant:18].active = YES;
    UIStackView *labelRow = [[UIStackView alloc] initWithArrangedSubviews:@[icon, label]];
    labelRow.translatesAutoresizingMaskIntoConstraints = NO;
    labelRow.axis = UILayoutConstraintAxisHorizontal;
    labelRow.spacing = 7;
    labelRow.alignment = UIStackViewAlignmentCenter;
    UIStackView *stack = PouraStoryStack(8);
    [stack addArrangedSubview:labelRow];
    [stack addArrangedSubview:field];
    UIView *tile = [[UIView alloc] init];
    tile.translatesAutoresizingMaskIntoConstraints = NO;
    [PouraTheme pouraStyleInsetTile:tile];
    [tile addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [stack.topAnchor constraintEqualToAnchor:tile.topAnchor constant:14],
        [stack.leadingAnchor constraintEqualToAnchor:tile.leadingAnchor constant:14],
        [stack.trailingAnchor constraintEqualToAnchor:tile.trailingAnchor constant:-14],
        [stack.bottomAnchor constraintEqualToAnchor:tile.bottomAnchor constant:-14]
    ]];
    return tile;
}

- (void)chooseBean {
    if (_beans.count == 0) {
        [self showBrewValidationMessage:@"Please add a Coffee Bean first." focus:nil];
        return;
    }
    UIAlertController *sheet = [UIAlertController alertControllerWithTitle:@"Coffee Bean" message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    for (CoffeeBean *bean in _beans) {
        NSString *title = bean.name.length ? bean.name : @"Bean";
        [sheet addAction:[UIAlertAction actionWithTitle:title style:UIAlertActionStyleDefault handler:^(__unused UIAlertAction *action) {
            self->_selectedBean = bean;
            self->_beanField.text = bean.name;
            UILabel *valueLabel = (UILabel *)[self->_beanButton.superview viewWithTag:PouraBrewStageChoiceValueTag];
            valueLabel.text = bean.name.length ? bean.name : @"Bean";
        }]];
    }
    [sheet addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:sheet animated:YES completion:nil];
}

- (void)chooseMethod {
    PouraPresentPouraChoices(self, @"Brew Method", PouraBrewMethods(), ^(NSString *item) {
        self->_methodField.text = item;
        UILabel *valueLabel = (UILabel *)[self->_methodButton.superview viewWithTag:PouraBrewStageChoiceValueTag];
        valueLabel.text = item;
    });
}

- (void)sealBrewTry {
    if (![self validateBrewForm] || ![_media catchCupFit]) return;
    _brew = [[PouraBrewJournal sharedJournal] beginBrewTryDraft];
    _brew.beanId = _selectedBean.beanId; _brew.beanName = _selectedBean.name; _brew.method = [self brewTrimmedText:_methodField.text];
    _brew.coffeeDose = [PouraCraftFormKit pouraDoseNumberFromText:[self brewTrimmedText:_doseField.text]]; _brew.waterAmount = [PouraCraftFormKit pouraDoseNumberFromText:[self brewTrimmedText:_waterField.text]]; _brew.waterTemperature = [PouraCraftFormKit pouraDoseNumberFromText:[self brewTrimmedText:_tempField.text]]; _brew.brewTimeSeconds = [PouraCraftFormKit pouraDoseNumberFromText:[self brewTrimmedText:_timeField.text]];
    _brew.grinderSetting = [self brewTrimmedText:_grinderField.text]; _brew.adjustmentNote = [self brewTrimmedText:_adjustField.text]; _brew.tasteNote = [self brewTrimmedText:_tasteField.text]; _brew.nextAdjustment = [self brewTrimmedText:_nextField.text]; _brew.flavorTags = [self brewTrimmedText:_tagsField.text];
    _brew.acidity = PouraTasteScore(_acidity.pouraTasteValue); _brew.sweetness = PouraTasteScore(_sweetness.pouraTasteValue); _brew.bitterness = PouraTasteScore(_bitterness.pouraTasteValue); _brew.body = PouraTasteScore(_body.pouraTasteValue); _brew.clarity = PouraTasteScore(_clarity.pouraTasteValue); _brew.finish = PouraTasteScore(_finish.pouraTasteValue); _brew.rating = PouraTasteScore(_rating.pouraTasteValue);
    BOOL saved = [_media recipeVersion:_brew recipeRevision:^{
        [[PouraBrewJournal sharedJournal] sealBrewTry:self->_brew];
    }];
    if (!saved) return;
    [self.navigationController popViewControllerAnimated:YES];
}

- (BOOL)validateBrewForm {
    if (!_selectedBean) {
        [self showBrewValidationMessage:@"Please choose a Coffee Bean." focus:nil];
        return NO;
    }
    NSString *method = [self brewTrimmedText:_methodField.text];
    if (method.length == 0 || ![PouraBrewMethods() containsObject:method]) {
        [self showBrewValidationMessage:@"Please choose a valid Brew Method." focus:nil];
        return NO;
    }
    NSDecimalNumber *dose = [self brewNumberFromField:_doseField pouraTitle:@"Coffee Dose" pouraRequired:YES];
    if (!dose) { return NO; }
    if (dose.doubleValue <= 0 || dose.doubleValue > 100) {
        [self showBrewValidationMessage:@"Coffee Dose should be between 0 and 100g." focus:_doseField];
        return NO;
    }
    NSDecimalNumber *water = [self brewNumberFromField:_waterField pouraTitle:@"Water Amount" pouraRequired:YES];
    if (!water) { return NO; }
    if (water.doubleValue <= 0 || water.doubleValue > 2000) {
        [self showBrewValidationMessage:@"Water Amount should be between 0 and 2000g." focus:_waterField];
        return NO;
    }
    double ratio = water.doubleValue / dose.doubleValue;
    if (ratio < 5 || ratio > 30) {
        [self showBrewValidationMessage:@"The ratio looks unusual. Please check dose and water amount." focus:_waterField];
        return NO;
    }
    NSDecimalNumber *temperature = [self brewNumberFromField:_tempField pouraTitle:@"Water Temperature" pouraRequired:NO];
    NSString *temperatureText = [self brewTrimmedText:_tempField.text];
    if (!temperature && temperatureText.length) { return NO; }
    if (temperature && (temperature.doubleValue < 40 || temperature.doubleValue > 100)) {
        [self showBrewValidationMessage:@"Water Temperature should be between 40C and 100C." focus:_tempField];
        return NO;
    }
    NSDecimalNumber *time = [self brewNumberFromField:_timeField pouraTitle:@"Brew Time" pouraRequired:NO];
    NSString *timeText = [self brewTrimmedText:_timeField.text];
    if (!time && timeText.length) { return NO; }
    if (time && (time.doubleValue <= 0 || time.doubleValue > 1800)) {
        [self showBrewValidationMessage:@"Brew Time should be between 1 and 1800 seconds." focus:_timeField];
        return NO;
    }
    return YES;
}

- (NSDecimalNumber *)brewNumberFromField:(UITextField *)field pouraTitle:(NSString *)title pouraRequired:(BOOL)required {
    NSString *text = [self brewTrimmedText:field.text];
    if (text.length == 0) {
        if (required) {
            [self showBrewValidationMessage:[NSString stringWithFormat:@"%@ is required.", title] focus:field];
        }
        return nil;
    }
    NSDecimalNumber *number = [PouraCraftFormKit pouraDoseNumberFromText:text];
    if (!number) {
        [self showBrewValidationMessage:[NSString stringWithFormat:@"%@ needs to be a valid number.", title] focus:field];
        return nil;
    }
    return number;
}

- (NSString *)brewTrimmedText:(NSString *)text {
    return [text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet] ?: @"";
}

- (void)showBrewValidationMessage:(NSString *)message focus:(UITextField *)field {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Check Brew" message:message preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:^(__unused UIAlertAction *action) {
        [field becomeFirstResponder];
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [_media crispFinish];
}

@end

@implementation PouraTuningTrailController {
    NSArray<BrewTry *> *_brews; BOOL _sortByRating;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Tuning";
    self.navigationItem.title = @"";
    self.navigationItem.largeTitleDisplayMode = UINavigationItemLargeTitleDisplayModeNever;
    self.tableView.backgroundColor = [PouraTheme pouraCanvasColor];
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.contentInset = UIEdgeInsetsMake(8, 0, 24, 0);
    [self.tableView registerClass:PouraTuneTrailCell.class forCellReuseIdentifier:PouraTuneTrailReuseCup];
}

- (void)viewWillAppear:(BOOL)animated {
    [self.navigationController.navigationBar setPrefersLargeTitles:NO];
    self.navigationItem.largeTitleDisplayMode = UINavigationItemLargeTitleDisplayModeNever;
    [super viewWillAppear:animated];
    [self reloadBrews];
}
- (void)toggleSort { _sortByRating = !_sortByRating; [self reloadBrews]; }
- (void)reloadBrews { _brews = [[PouraBrewJournal sharedJournal] allBrewTriesSortedByRating:_sortByRating]; [self.tableView reloadData]; }
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section { return _brews.count ? _brews.count + 1 : 2; }
- (CGFloat)tableView:(UITableView *)tableView estimatedHeightForRowAtIndexPath:(NSIndexPath *)indexPath { return indexPath.row == 0 ? 210 : 144; }
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath { return UITableViewAutomaticDimension; }
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row == 0) {
        return [self tuningHomeCell];
    }
    if (_brews.count == 0) {
        return PouraQuietCupCell(@"Start your first Brew Try and tune your cup over time.");
    }
    PouraTuneTrailCell *cell = [tableView dequeueReusableCellWithIdentifier:PouraTuneTrailReuseCup forIndexPath:indexPath];
    [cell tuneWithBrewTry:_brews[indexPath.row - 1]];
    return cell;
}
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (_brews.count == 0 || indexPath.row == 0) { return; }
    [self.navigationController pushViewController:[[PouraBrewStoryController alloc] initWithBrew:_brews[indexPath.row - 1]] animated:YES];
}

- (UITableViewCell *)tuningHomeCell {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    cell.backgroundColor = UIColor.clearColor;
    cell.contentView.backgroundColor = UIColor.clearColor;
    cell.selectionStyle = UITableViewCellSelectionStyleNone;

    UIView *card = [[UIView alloc] init];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    [PouraTheme pouraStyleStoryCard:card];

    UIStackView *stats = [[UIStackView alloc] initWithArrangedSubviews:@[
        [self tuningStatTileWithPouraValue:[NSString stringWithFormat:@"%lu", (unsigned long)_brews.count] pouraLabel:@"Tries"],
        [self tuningStatTileWithPouraValue:[self tuningAverageRatingText] pouraLabel:@"Avg Rating"]
    ]];
    stats.translatesAutoresizingMaskIntoConstraints = NO;
    stats.axis = UILayoutConstraintAxisHorizontal;
    stats.spacing = 10;
    stats.distribution = UIStackViewDistributionFillEqually;

    UISegmentedControl *sort = [[UISegmentedControl alloc] initWithItems:@[@"Date", @"Rating"]];
    sort.translatesAutoresizingMaskIntoConstraints = NO;
    sort.selectedSegmentIndex = _sortByRating ? 1 : 0;
    sort.selectedSegmentTintColor = [PouraTheme pouraCoffeeWashColor];
    [sort setTitleTextAttributes:@{NSForegroundColorAttributeName: [PouraTheme pouraCoffeeBrown], NSFontAttributeName: [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold]} forState:UIControlStateSelected];
    [sort setTitleTextAttributes:@{NSForegroundColorAttributeName: UIColor.secondaryLabelColor, NSFontAttributeName: [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold]} forState:UIControlStateNormal];
    [sort addTarget:self action:@selector(changeTuningSort:) forControlEvents:UIControlEventValueChanged];

    UIStackView *stack = PouraStoryStack(16);
    [stack addArrangedSubview:stats];
    [stack addArrangedSubview:sort];
    [card addSubview:stack];
    [cell.contentView addSubview:card];
    [NSLayoutConstraint activateConstraints:@[
        [card.topAnchor constraintEqualToAnchor:cell.contentView.topAnchor constant:6],
        [card.leadingAnchor constraintEqualToAnchor:cell.contentView.leadingAnchor constant:12],
        [card.trailingAnchor constraintEqualToAnchor:cell.contentView.trailingAnchor constant:-12],
        [card.bottomAnchor constraintEqualToAnchor:cell.contentView.bottomAnchor constant:-10],
        [sort.heightAnchor constraintEqualToConstant:36],
        [stack.topAnchor constraintEqualToAnchor:card.topAnchor constant:20],
        [stack.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:18],
        [stack.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-18],
        [stack.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-20]
    ]];
    return cell;
}

- (void)changeTuningSort:(UISegmentedControl *)control {
    _sortByRating = control.selectedSegmentIndex == 1;
    [self reloadBrews];
}

- (UIView *)tuningStatTileWithPouraValue:(NSString *)value pouraLabel:(NSString *)label {
    UIView *tile = [[UIView alloc] init];
    tile.translatesAutoresizingMaskIntoConstraints = NO;
    tile.backgroundColor = [PouraTheme pouraParchmentColor];
    tile.layer.cornerRadius = 16;
    UILabel *valueLabel = [PouraTheme pouraLabelWithText:value font:[UIFont systemFontOfSize:20 weight:UIFontWeightBold] color:UIColor.labelColor];
    valueLabel.textAlignment = NSTextAlignmentCenter;
    valueLabel.numberOfLines = 1;
    UILabel *labelView = [PouraTheme pouraLabelWithText:label font:[UIFont systemFontOfSize:11 weight:UIFontWeightBold] color:UIColor.secondaryLabelColor];
    labelView.textAlignment = NSTextAlignmentCenter;
    labelView.numberOfLines = 1;
    UIStackView *stack = PouraStoryStack(4);
    [stack addArrangedSubview:valueLabel];
    [stack addArrangedSubview:labelView];
    [tile addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [tile.heightAnchor constraintGreaterThanOrEqualToConstant:70],
        [stack.centerYAnchor constraintEqualToAnchor:tile.centerYAnchor],
        [stack.leadingAnchor constraintEqualToAnchor:tile.leadingAnchor constant:8],
        [stack.trailingAnchor constraintEqualToAnchor:tile.trailingAnchor constant:-8]
    ]];
    return tile;
}

- (NSString *)tuningAverageRatingText {
    CGFloat total = 0;
    NSUInteger count = 0;
    for (BrewTry *brew in _brews) {
        if (brew.rating.integerValue > 0) {
            total += brew.rating.floatValue;
            count += 1;
        }
    }
    return count ? [NSString stringWithFormat:@"%.1f", total / count] : @"-";
}

@end

@implementation PouraBeanStoryController {
    pourRhythmSketch *_media;
    CoffeeBean *_bean; NSArray<BrewTry *> *_brews;
}

- (instancetype)initWithBean:(CoffeeBean *)bean { self = [super initWithStyle:UITableViewStylePlain]; if (self) { _bean = bean; } return self; }
- (void)viewDidLoad {
    [super viewDidLoad];
    _media = [[pourRhythmSketch alloc] brewRatio:self duplicateSample:_bean roastDegree:NO mapleSap:YES];
    self.title = _bean.name;
    self.navigationItem.largeTitleDisplayMode = UINavigationItemLargeTitleDisplayModeNever;
    self.edgesForExtendedLayout = UIRectEdgeNone;
    self.extendedLayoutIncludesOpaqueBars = NO;
    self.tableView.backgroundColor = [PouraTheme pouraCanvasColor];
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    self.tableView.contentInset = UIEdgeInsetsMake(0, 0, 22, 0);
    self.tableView.rowHeight = UITableViewAutomaticDimension;
    self.tableView.estimatedRowHeight = 180;
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"Edit" style:UIBarButtonItemStylePlain target:self action:@selector(editBean)];
    self.navigationItem.rightBarButtonItem.tintColor = [PouraTheme pouraCoffeeBrown];
}
- (void)viewWillAppear:(BOOL)animated {
    [self.navigationController.navigationBar setPrefersLargeTitles:NO];
    [super viewWillAppear:animated];
    [_media weeklyRotation];
    if (_bean.isDeleted) {
        [self.navigationController popViewControllerAnimated:NO];
        return;
    }
    self.title = _bean.name;
    _brews = [[PouraBrewJournal sharedJournal] brewTriesForBean:_bean];
    [self.tableView reloadData];
}
- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [_media crispFinish];
    if (self.isMovingFromParentViewController) {
        [self.navigationController.navigationBar setPrefersLargeTitles:YES];
    }
}
- (void)editBean { [self.navigationController pushViewController:[[PouraBeanComposerController alloc] initWithBean:_bean] animated:YES]; }
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView { return 7; }
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (section != 5) { return 1; }
    return _brews.count ? _brews.count + 1 : 1;
}
- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section { return 0.01; }
- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section { return 0.01; }
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section == 0) { return [self beanStoryCellWithView:[self beanHeroCard] selection:NO]; }
    if (indexPath.section == 1) { return [self beanStoryCellWithView:[self beanOriginPanel] selection:NO]; }
    if (indexPath.section == 2) { return [self beanStoryCellWithView:[self beanRoastStoryPanel] selection:NO]; }
    if (indexPath.section == 3) { return [self beanStoryCellWithView:[self beanMemoryPanel] selection:NO]; }
    if (indexPath.section == 4) { return [self beanStoryCellWithView:[self beanBestCupPanel] selection:NO]; }
    if (indexPath.section == 6) { return [self beanStoryCellWithView:[self beanManagePanel] selection:NO]; }
    if (_brews.count == 0) {
        return [self beanStoryCellWithView:[self beanEmptyBrewPanel] selection:NO];
    }
    if (indexPath.row == 0) {
        return [self beanStoryCellWithView:[self beanBrewListHeaderPanel] selection:NO];
    }
    return [self beanStoryCellWithView:[self beanBrewRowCard:_brews[indexPath.row - 1]] selection:YES];
}
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (indexPath.section == 5 && _brews.count && indexPath.row > 0) { [self.navigationController pushViewController:[[PouraBrewStoryController alloc] initWithBrew:_brews[indexPath.row - 1]] animated:YES]; }
}

- (UITableViewCell *)beanStoryCellWithView:(UIView *)view selection:(BOOL)selection {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    cell.backgroundColor = UIColor.clearColor;
    cell.contentView.backgroundColor = UIColor.clearColor;
    cell.selectionStyle = selection ? UITableViewCellSelectionStyleDefault : UITableViewCellSelectionStyleNone;
    [cell.contentView addSubview:view];
    [NSLayoutConstraint activateConstraints:@[
        [view.topAnchor constraintEqualToAnchor:cell.contentView.topAnchor constant:5],
        [view.leadingAnchor constraintEqualToAnchor:cell.contentView.leadingAnchor constant:12],
        [view.trailingAnchor constraintEqualToAnchor:cell.contentView.trailingAnchor constant:-12],
        [view.bottomAnchor constraintEqualToAnchor:cell.contentView.bottomAnchor constant:-5]
    ]];
    return cell;
}

- (UIColor *)beanStoryTint {
    return [UIColor colorWithDynamicProvider:^UIColor *(UITraitCollection *traitCollection) {
        if (traitCollection.userInterfaceStyle == UIUserInterfaceStyleDark) {
            return [UIColor colorWithRed:0.20 green:0.165 blue:0.13 alpha:1.0];
        }
        return [UIColor colorWithRed:0.985 green:0.94 blue:0.84 alpha:1.0];
    }];
}

- (UIView *)beanHeroCard {
    UIView *card = [[UIView alloc] init];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    [PouraTheme pouraStyleStoryCard:card];

    UIView *iconWrap = [[UIView alloc] init];
    iconWrap.translatesAutoresizingMaskIntoConstraints = NO;
    iconWrap.backgroundColor = [PouraTheme pouraCoffeeWashColor];
    iconWrap.layer.cornerRadius = 28;
    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"leaf.fill"]];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.tintColor = [PouraTheme pouraCoffeeBrown];
    [iconWrap addSubview:icon];

    UILabel *eyebrow = [PouraTheme pouraLabelWithText:@"BEAN CARD" font:[UIFont systemFontOfSize:12 weight:UIFontWeightBold] color:[PouraTheme pouraCoffeeBrown]];
    UILabel *name = [PouraTheme pouraLabelWithText:PouraCupText(_bean.name) font:[UIFont systemFontOfSize:30 weight:UIFontWeightBold] color:UIColor.labelColor];
    UILabel *origin = [PouraTheme pouraLabelWithText:[NSString stringWithFormat:@"%@  /  %@", PouraCupText(_bean.origin), PouraCupText(_bean.process)] font:[UIFont systemFontOfSize:15 weight:UIFontWeightMedium] color:UIColor.secondaryLabelColor];
    UIStackView *copy = PouraStoryStack(5);
    [copy addArrangedSubview:eyebrow];
    [copy addArrangedSubview:name];
    [copy addArrangedSubview:origin];

    UIStackView *top = [[UIStackView alloc] initWithArrangedSubviews:@[iconWrap, copy]];
    top.translatesAutoresizingMaskIntoConstraints = NO;
    top.axis = UILayoutConstraintAxisHorizontal;
    top.spacing = 15;
    top.alignment = UIStackViewAlignmentCenter;

    UIStackView *chips = [[UIStackView alloc] initWithArrangedSubviews:@[
        [self beanStoryChip:[NSString stringWithFormat:@"%@/5", _bean.rating ?: @0] pouraSymbol:@"star.fill"],
        [self beanStoryChip:PouraCupText(_bean.roastLevel) pouraSymbol:@"flame.fill"],
        [self beanStoryChip:_bean.remainingGrams ? [NSString stringWithFormat:@"%@g left", _bean.remainingGrams] : @"-g left" pouraSymbol:@"gauge"]
    ]];
    chips.translatesAutoresizingMaskIntoConstraints = NO;
    chips.axis = UILayoutConstraintAxisHorizontal;
    chips.spacing = 8;
    chips.alignment = UIStackViewAlignmentLeading;

    UIStackView *stack = PouraStoryStack(17);
    [stack addArrangedSubview:top];
    [stack addArrangedSubview:chips];
    if (_media.lightExposure) [stack addArrangedSubview:_media.opticalClarity];
    [card addSubview:stack];

    [NSLayoutConstraint activateConstraints:@[
        [iconWrap.widthAnchor constraintEqualToConstant:56],
        [iconWrap.heightAnchor constraintEqualToConstant:56],
        [icon.widthAnchor constraintEqualToConstant:24],
        [icon.heightAnchor constraintEqualToConstant:24],
        [icon.centerXAnchor constraintEqualToAnchor:iconWrap.centerXAnchor],
        [icon.centerYAnchor constraintEqualToAnchor:iconWrap.centerYAnchor],
        [stack.topAnchor constraintEqualToAnchor:card.topAnchor constant:22],
        [stack.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:20],
        [stack.trailingAnchor constraintLessThanOrEqualToAnchor:card.trailingAnchor constant:-20],
        [stack.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-22]
    ]];
    return card;
}

- (UIView *)beanOriginPanel {
    UIStackView *content = PouraStoryStack(12);
    [content addArrangedSubview:[self beanStoryInfoTileWithTitle:@"Origin" pouraValue:PouraCupText(_bean.origin) pouraSymbol:@"mappin.and.ellipse"]];
    [content addArrangedSubview:[self beanStoryInfoTileWithTitle:@"Process" pouraValue:PouraCupText(_bean.process) pouraSymbol:@"sparkles"]];
    return [self beanStoryPanelWithNumber:@"01" pouraTitle:@"Coffee Bean Identity" pouraCaption:@"Where this coffee starts." pouraContent:content];
}

- (UIView *)beanRoastStoryPanel {
    UIStackView *content = PouraStoryStack(12);
    [content addArrangedSubview:[self beanStoryInfoTileWithTitle:@"Roast Level" pouraValue:PouraCupText(_bean.roastLevel) pouraSymbol:@"flame.fill"]];
    [content addArrangedSubview:[self beanStoryPairedWithLeft:[self beanStoryInfoTileWithTitle:@"Roast Date" pouraValue:[PouraBrewClock pouraShortCupDate:_bean.roastDate] pouraSymbol:@"calendar"] right:[self beanStoryInfoTileWithTitle:@"Opened Date" pouraValue:[PouraBrewClock pouraShortCupDate:_bean.openedDate] pouraSymbol:@"shippingbox.fill"]]];
    return [self beanStoryPanelWithNumber:@"02" pouraTitle:@"Roast Window" pouraCaption:@"How fresh this bag feels today." pouraContent:content];
}

- (UIView *)beanMemoryPanel {
    UIStackView *content = PouraStoryStack(12);
    [content addArrangedSubview:[self beanStoryInfoTileWithTitle:@"Official Flavor Notes" pouraValue:PouraCupText(_bean.officialFlavorNotes) pouraSymbol:@"tag.fill"]];
    [content addArrangedSubview:[self beanStoryInfoTileWithTitle:@"Your Notes" pouraValue:PouraCupText(_bean.userNotes) pouraSymbol:@"square.and.pencil"]];
    return [self beanStoryPanelWithNumber:@"03" pouraTitle:@"Taste Memory" pouraCaption:@"The clues you want to notice again." pouraContent:content];
}

- (UIView *)beanBestCupPanel {
    BrewTry *best = [[PouraBrewJournal sharedJournal] bestCupForBean:_bean];
    NSString *value = best ? [NSString stringWithFormat:@"%@  %@/5", PouraCupText(best.method), best.rating ?: @0] : @"No Best Cup marked yet.";
    NSString *caption = best ? PouraCupText(best.tasteNote) : @"Mark a Brew Try as Best Cup when one lands close to your taste.";
    UIStackView *content = PouraStoryStack(12);
    [content addArrangedSubview:[self beanStoryInfoTileWithTitle:@"Best Cup" pouraValue:value pouraSymbol:@"heart.fill"]];
    [content addArrangedSubview:[self beanStoryNoteTile:caption]];
    return [self beanStoryPanelWithNumber:@"04" pouraTitle:@"Best Cup" pouraCaption:@"The cup this bag is teaching you toward." pouraContent:content];
}

- (UIView *)beanEmptyBrewPanel {
    UIStackView *content = PouraStoryStack(12);
    [content addArrangedSubview:[self beanStoryNoteTile:@"No Brew Tries for this Coffee Bean yet. Start a Brew Try and this shelf will begin to tell a richer story."]];
    return [self beanStoryPanelWithNumber:@"05" pouraTitle:@"Brew Tries" pouraCaption:@"Every cup recorded with this Coffee Bean." pouraContent:content];
}

- (UIView *)beanBrewListHeaderPanel {
    UIStackView *content = PouraStoryStack(12);
    NSString *countText = [NSString stringWithFormat:@"%lu recorded %@", (unsigned long)_brews.count, _brews.count == 1 ? @"Brew Try" : @"Brew Tries"];
    [content addArrangedSubview:[self beanStoryInfoTileWithTitle:@"Brew Count" pouraValue:countText pouraSymbol:@"cup.and.saucer.fill"]];
    return [self beanStoryPanelWithNumber:@"05" pouraTitle:@"Brew Tries" pouraCaption:@"Every cup recorded with this Coffee Bean." pouraContent:content];
}

- (UIView *)beanManagePanel {
    UIStackView *content = PouraStoryStack(12);
    NSString *countText = [NSString stringWithFormat:@"Deletes this Coffee Bean and %lu related %@", (unsigned long)_brews.count, _brews.count == 1 ? @"Brew Try" : @"Brew Tries"];
    [content addArrangedSubview:[self beanStoryNoteTile:countText]];
    UIButton *delete = [PouraTheme pouraPillButtonWithTitle:@"Delete Coffee Bean" systemImage:@"trash"];
    [delete setTitleColor:UIColor.systemRedColor forState:UIControlStateNormal];
    delete.tintColor = UIColor.systemRedColor;
    [delete addTarget:self action:@selector(confirmDeleteBean) forControlEvents:UIControlEventTouchUpInside];
    [content addArrangedSubview:delete];
    return [self beanStoryPanelWithNumber:@"06" pouraTitle:@"Manage Coffee Bean" pouraCaption:@"Remove this bag from your local shelf." pouraContent:content];
}

- (UIView *)beanBrewRowCard:(BrewTry *)brew {
    UIView *card = [[UIView alloc] init];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    card.backgroundColor = [self beanStoryTint];
    card.layer.cornerRadius = 22;

    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"cup.and.saucer.fill"]];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.tintColor = [PouraTheme pouraCoffeeBrown];
    UILabel *method = [PouraTheme pouraLabelWithText:PouraCupText(brew.method) font:[UIFont systemFontOfSize:20 weight:UIFontWeightBold] color:UIColor.labelColor];
    UILabel *date = [PouraTheme pouraLabelWithText:[PouraBrewClock pouraShortCupDate:brew.createdAt] font:[UIFont systemFontOfSize:13 weight:UIFontWeightMedium] color:UIColor.secondaryLabelColor];
    UILabel *note = [PouraTheme pouraLabelWithText:PouraCupText(brew.adjustmentNote) font:[UIFont systemFontOfSize:14 weight:UIFontWeightRegular] color:UIColor.secondaryLabelColor];
    UILabel *rating = [PouraTheme pouraLabelWithText:[NSString stringWithFormat:@"%@/5", brew.rating ?: @0] font:[UIFont systemFontOfSize:13 weight:UIFontWeightBold] color:[PouraTheme pouraCoffeeBrown]];
    rating.textAlignment = NSTextAlignmentCenter;
    rating.backgroundColor = [PouraTheme pouraCoffeeWashColor];
    rating.layer.cornerRadius = 14;
    rating.layer.masksToBounds = YES;
    UIImageView *chevron = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"chevron.right"]];
    chevron.translatesAutoresizingMaskIntoConstraints = NO;
    chevron.tintColor = [PouraTheme pouraCoffeeBrown];

    UIStackView *copy = PouraStoryStack(4);
    [copy addArrangedSubview:method];
    [copy addArrangedSubview:date];
    [copy addArrangedSubview:note];
    UIStackView *row = [[UIStackView alloc] initWithArrangedSubviews:@[icon, copy, rating, chevron]];
    row.translatesAutoresizingMaskIntoConstraints = NO;
    row.axis = UILayoutConstraintAxisHorizontal;
    row.spacing = 12;
    row.alignment = UIStackViewAlignmentCenter;
    [card addSubview:row];
    [NSLayoutConstraint activateConstraints:@[
        [icon.widthAnchor constraintEqualToConstant:24],
        [icon.heightAnchor constraintEqualToConstant:24],
        [rating.widthAnchor constraintEqualToConstant:48],
        [rating.heightAnchor constraintEqualToConstant:28],
        [chevron.widthAnchor constraintEqualToConstant:12],
        [chevron.heightAnchor constraintEqualToConstant:18],
        [row.topAnchor constraintEqualToAnchor:card.topAnchor constant:17],
        [row.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:17],
        [row.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-17],
        [row.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-17]
    ]];
    return card;
}

- (UIView *)beanStoryPanelWithNumber:(NSString *)number pouraTitle:(NSString *)title pouraCaption:(NSString *)caption pouraContent:(UIView *)content {
    UIView *panel = [[UIView alloc] init];
    panel.translatesAutoresizingMaskIntoConstraints = NO;
    [PouraTheme pouraStyleStoryCard:panel];
    UILabel *numberLabel = [PouraTheme pouraLabelWithText:number font:[UIFont systemFontOfSize:14 weight:UIFontWeightBold] color:[PouraTheme pouraCoffeeBrown]];
    numberLabel.textAlignment = NSTextAlignmentCenter;
    numberLabel.backgroundColor = [PouraTheme pouraCoffeeWashColor];
    numberLabel.layer.cornerRadius = 15;
    numberLabel.layer.masksToBounds = YES;
    UILabel *titleLabel = [PouraTheme pouraLabelWithText:title font:[UIFont systemFontOfSize:24 weight:UIFontWeightBold] color:UIColor.labelColor];
    UILabel *captionLabel = [PouraTheme pouraLabelWithText:caption font:[UIFont systemFontOfSize:14 weight:UIFontWeightMedium] color:UIColor.secondaryLabelColor];
    UIStackView *copy = PouraStoryStack(3);
    [copy addArrangedSubview:titleLabel];
    if (caption.length) {
        [copy addArrangedSubview:captionLabel];
    }
    UIStackView *head = [[UIStackView alloc] initWithArrangedSubviews:@[numberLabel, copy]];
    head.translatesAutoresizingMaskIntoConstraints = NO;
    head.axis = UILayoutConstraintAxisHorizontal;
    head.spacing = 12;
    head.alignment = UIStackViewAlignmentTop;
    UIStackView *stack = PouraStoryStack(18);
    [stack addArrangedSubview:head];
    [stack addArrangedSubview:content];
    [panel addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [numberLabel.widthAnchor constraintEqualToConstant:36],
        [numberLabel.heightAnchor constraintEqualToConstant:30],
        [stack.topAnchor constraintEqualToAnchor:panel.topAnchor constant:20],
        [stack.leadingAnchor constraintEqualToAnchor:panel.leadingAnchor constant:18],
        [stack.trailingAnchor constraintEqualToAnchor:panel.trailingAnchor constant:-18],
        [stack.bottomAnchor constraintEqualToAnchor:panel.bottomAnchor constant:-20]
    ]];
    return panel;
}

- (UIView *)beanStoryInfoTileWithTitle:(NSString *)title pouraValue:(NSString *)value pouraSymbol:(NSString *)symbol {
    UIView *tile = [[UIView alloc] init];
    tile.translatesAutoresizingMaskIntoConstraints = NO;
    tile.backgroundColor = [self beanStoryTint];
    tile.layer.cornerRadius = 18;
    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:symbol]];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.tintColor = [PouraTheme pouraCoffeeBrown];
    icon.contentMode = UIViewContentModeScaleAspectFit;
    UILabel *titleLabel = [PouraTheme pouraLabelWithText:title font:[UIFont systemFontOfSize:12 weight:UIFontWeightBold] color:UIColor.secondaryLabelColor];
    UIStackView *top = [[UIStackView alloc] initWithArrangedSubviews:@[icon, titleLabel]];
    top.translatesAutoresizingMaskIntoConstraints = NO;
    top.axis = UILayoutConstraintAxisHorizontal;
    top.spacing = 8;
    top.alignment = UIStackViewAlignmentCenter;
    UILabel *valueLabel = [PouraTheme pouraLabelWithText:value font:[UIFont systemFontOfSize:18 weight:UIFontWeightSemibold] color:UIColor.labelColor];
    UIStackView *stack = PouraStoryStack(9);
    [stack addArrangedSubview:top];
    [stack addArrangedSubview:valueLabel];
    [tile addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [icon.widthAnchor constraintEqualToConstant:18],
        [icon.heightAnchor constraintEqualToConstant:18],
        [stack.topAnchor constraintEqualToAnchor:tile.topAnchor constant:15],
        [stack.leadingAnchor constraintEqualToAnchor:tile.leadingAnchor constant:15],
        [stack.trailingAnchor constraintEqualToAnchor:tile.trailingAnchor constant:-15],
        [stack.bottomAnchor constraintEqualToAnchor:tile.bottomAnchor constant:-15]
    ]];
    return tile;
}

- (UIView *)beanStoryNoteTile:(NSString *)text {
    UILabel *label = [PouraTheme pouraLabelWithText:text font:[UIFont systemFontOfSize:15 weight:UIFontWeightMedium] color:UIColor.secondaryLabelColor];
    UIView *tile = [[UIView alloc] init];
    tile.translatesAutoresizingMaskIntoConstraints = NO;
    tile.backgroundColor = [self beanStoryTint];
    tile.layer.cornerRadius = 18;
    [tile addSubview:label];
    [NSLayoutConstraint activateConstraints:@[
        [label.topAnchor constraintEqualToAnchor:tile.topAnchor constant:16],
        [label.leadingAnchor constraintEqualToAnchor:tile.leadingAnchor constant:16],
        [label.trailingAnchor constraintEqualToAnchor:tile.trailingAnchor constant:-16],
        [label.bottomAnchor constraintEqualToAnchor:tile.bottomAnchor constant:-16]
    ]];
    return tile;
}

- (UIView *)beanStoryPairedWithLeft:(UIView *)left right:(UIView *)right {
    UIStackView *row = [[UIStackView alloc] initWithArrangedSubviews:@[left, right]];
    row.translatesAutoresizingMaskIntoConstraints = NO;
    row.axis = UILayoutConstraintAxisHorizontal;
    row.spacing = 12;
    row.distribution = UIStackViewDistributionFillEqually;
    return row;
}

- (UIView *)beanStoryChip:(NSString *)text pouraSymbol:(NSString *)symbol {
    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:symbol]];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.tintColor = [PouraTheme pouraCoffeeBrown];
    UILabel *label = [PouraTheme pouraLabelWithText:text font:[UIFont systemFontOfSize:12 weight:UIFontWeightBold] color:[PouraTheme pouraCoffeeBrown]];
    label.numberOfLines = 1;
    label.lineBreakMode = NSLineBreakByClipping;
    [label setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    [label setContentCompressionResistancePriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    UIStackView *chip = [[UIStackView alloc] initWithArrangedSubviews:@[icon, label]];
    chip.translatesAutoresizingMaskIntoConstraints = NO;
    chip.axis = UILayoutConstraintAxisHorizontal;
    chip.spacing = 5;
    chip.alignment = UIStackViewAlignmentCenter;
    chip.backgroundColor = [PouraTheme pouraCoffeeWashColor];
    chip.layer.cornerRadius = 14;
    chip.layer.masksToBounds = YES;
    chip.layoutMargins = UIEdgeInsetsMake(7, 9, 7, 9);
    chip.layoutMarginsRelativeArrangement = YES;
    [chip setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    [chip setContentCompressionResistancePriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    [NSLayoutConstraint activateConstraints:@[
        [icon.widthAnchor constraintEqualToConstant:13],
        [icon.heightAnchor constraintEqualToConstant:13]
    ]];
    return chip;
}

- (void)confirmDeleteBean {
    NSString *message = [NSString stringWithFormat:@"This will delete \"%@\" and %lu related %@ from your local journal.", PouraCupText(_bean.name), (unsigned long)_brews.count, _brews.count == 1 ? @"Brew Try" : @"Brew Tries"];
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Delete Coffee Bean?" message:message preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"Delete" style:UIAlertActionStyleDestructive handler:^(__unused UIAlertAction *action) {
        [[PouraBeanCellar sharedCellar] discardBeanAndItsBrews:self->_bean];
        [self.navigationController popViewControllerAnimated:YES];
    }]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

@end

@implementation PouraBrewStoryController {
    pourRhythmSketch *_media;
    BrewTry *_brew;
}

- (instancetype)initWithBrew:(BrewTry *)brew { self = [super initWithStyle:UITableViewStylePlain]; if (self) { _brew = brew; } return self; }
- (void)viewDidLoad {
    [super viewDidLoad];
    _media = [[pourRhythmSketch alloc] brewRatio:self duplicateSample:_brew roastDegree:YES mapleSap:YES];
    self.title = PouraCupText(_brew.beanName);
    self.navigationItem.largeTitleDisplayMode = UINavigationItemLargeTitleDisplayModeNever;
    self.edgesForExtendedLayout = UIRectEdgeNone;
    self.extendedLayoutIncludesOpaqueBars = NO;
    self.tableView.backgroundColor = [PouraTheme pouraCanvasColor];
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    self.tableView.contentInset = UIEdgeInsetsMake(0, 0, 24, 0);
    self.tableView.rowHeight = UITableViewAutomaticDimension;
    self.tableView.estimatedRowHeight = 180;
    UIBarButtonItem *delete = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemTrash target:self action:@selector(confirmDelete)];
    UIBarButtonItem *best = [[UIBarButtonItem alloc] initWithTitle:@"Best Cup" style:UIBarButtonItemStylePlain target:self action:@selector(toggleBest)];
    delete.tintColor = [PouraTheme pouraCoffeeBrown];
    best.tintColor = [PouraTheme pouraCoffeeBrown];
    self.navigationItem.rightBarButtonItems = @[delete, best];
}
- (void)viewWillAppear:(BOOL)animated {
    [self.navigationController.navigationBar setPrefersLargeTitles:NO];
    [super viewWillAppear:animated];
    [_media weeklyRotation];
}
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView { return 6; }
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section { return 1; }
- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section { return 0.01; }
- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section { return 0.01; }
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section == 0) { return [self brewStoryCellWithView:[self brewStoryHeroCard]]; }
    if (indexPath.section == 1) { return [self brewStoryCellWithView:[self brewStoryRecipePanel]]; }
    if (indexPath.section == 2) { return [self brewStoryCellWithView:[self brewStoryNotesPanel]]; }
    if (indexPath.section == 3) { return [self brewStoryCellWithView:[self brewStoryTastePanel]]; }
    if (indexPath.section == 4) { return [self brewStoryCellWithView:[self brewStoryFlavorPanel]]; }
    return [self brewStoryCellWithView:[self brewStoryActionPanel]];
}
- (UITableViewCell *)brewStoryCellWithView:(UIView *)view {
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
    cell.accessibilityElements = @[view];
    cell.backgroundColor = UIColor.clearColor;
    cell.contentView.backgroundColor = UIColor.clearColor;
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    [cell.contentView addSubview:view];
    [NSLayoutConstraint activateConstraints:@[
        [view.topAnchor constraintEqualToAnchor:cell.contentView.topAnchor constant:5],
        [view.leadingAnchor constraintEqualToAnchor:cell.contentView.leadingAnchor constant:12],
        [view.trailingAnchor constraintEqualToAnchor:cell.contentView.trailingAnchor constant:-12],
        [view.bottomAnchor constraintEqualToAnchor:cell.contentView.bottomAnchor constant:-5]
    ]];
    return cell;
}
- (UIColor *)brewStoryTint {
    return [UIColor colorWithDynamicProvider:^UIColor *(UITraitCollection *traitCollection) {
        if (traitCollection.userInterfaceStyle == UIUserInterfaceStyleDark) {
            return [UIColor colorWithRed:0.20 green:0.165 blue:0.13 alpha:1.0];
        }
        return [UIColor colorWithRed:0.985 green:0.94 blue:0.84 alpha:1.0];
    }];
}
- (UIView *)brewStoryHeroCard {
    UIView *card = [[UIView alloc] init];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    [PouraTheme pouraStyleStoryCard:card];
    UIView *iconWrap = [[UIView alloc] init];
    iconWrap.translatesAutoresizingMaskIntoConstraints = NO;
    iconWrap.backgroundColor = [PouraTheme pouraCoffeeWashColor];
    iconWrap.layer.cornerRadius = 28;
    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"cup.and.saucer.fill"]];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.tintColor = [PouraTheme pouraCoffeeBrown];
    [iconWrap addSubview:icon];
    UILabel *eyebrow = [PouraTheme pouraLabelWithText:@"BREW TRY" font:[UIFont systemFontOfSize:12 weight:UIFontWeightBold] color:[PouraTheme pouraCoffeeBrown]];
    UILabel *bean = [PouraTheme pouraLabelWithText:PouraCupText(_brew.beanName) font:[UIFont systemFontOfSize:30 weight:UIFontWeightBold] color:UIColor.labelColor];
    UILabel *meta = [PouraTheme pouraLabelWithText:[NSString stringWithFormat:@"%@  /  %@", PouraCupText(_brew.method), [PouraBrewClock pouraShortCupDate:_brew.createdAt]] font:[UIFont systemFontOfSize:15 weight:UIFontWeightMedium] color:UIColor.secondaryLabelColor];
    UIStackView *copy = PouraStoryStack(5);
    [copy addArrangedSubview:eyebrow];
    [copy addArrangedSubview:bean];
    [copy addArrangedSubview:meta];
    UIStackView *top = [[UIStackView alloc] initWithArrangedSubviews:@[iconWrap, copy]];
    top.translatesAutoresizingMaskIntoConstraints = NO;
    top.axis = UILayoutConstraintAxisHorizontal;
    top.spacing = 15;
    top.alignment = UIStackViewAlignmentCenter;
    UIStackView *chips = [[UIStackView alloc] initWithArrangedSubviews:@[
        [self brewStoryChip:[NSString stringWithFormat:@"%@/5", _brew.rating ?: @0] pouraSymbol:@"star.fill"],
        [self brewStoryChip:_brew.ratio ? [NSString stringWithFormat:@"1:%@", _brew.ratio] : @"1:-" pouraSymbol:@"drop.fill"],
        [self brewStoryChip:_brew.isFavorite.boolValue ? @"Best Cup" : @"Try" pouraSymbol:_brew.isFavorite.boolValue ? @"heart.fill" : @"slider.horizontal.3"]
    ]];
    chips.translatesAutoresizingMaskIntoConstraints = NO;
    chips.axis = UILayoutConstraintAxisHorizontal;
    chips.spacing = 8;
    UIStackView *stack = PouraStoryStack(17);
    [stack addArrangedSubview:top];
    [stack addArrangedSubview:chips];
    [card addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [iconWrap.widthAnchor constraintEqualToConstant:56],
        [iconWrap.heightAnchor constraintEqualToConstant:56],
        [icon.widthAnchor constraintEqualToConstant:24],
        [icon.heightAnchor constraintEqualToConstant:24],
        [icon.centerXAnchor constraintEqualToAnchor:iconWrap.centerXAnchor],
        [icon.centerYAnchor constraintEqualToAnchor:iconWrap.centerYAnchor],
        [stack.topAnchor constraintEqualToAnchor:card.topAnchor constant:22],
        [stack.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:20],
        [stack.trailingAnchor constraintLessThanOrEqualToAnchor:card.trailingAnchor constant:-20],
        [stack.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-22]
    ]];
    return card;
}
- (UIView *)brewStoryRecipePanel {
    UIStackView *content = PouraStoryStack(12);
    [content addArrangedSubview:[self brewStoryPairedWithLeft:[self brewStoryInfoTileWithTitle:@"Dose" pouraValue:_brew.coffeeDose ? [NSString stringWithFormat:@"%@g", _brew.coffeeDose] : @"-" pouraSymbol:@"scalemass.fill"] right:[self brewStoryInfoTileWithTitle:@"Water" pouraValue:_brew.waterAmount ? [NSString stringWithFormat:@"%@g", _brew.waterAmount] : @"-" pouraSymbol:@"drop.fill"]]];
    [content addArrangedSubview:[self brewStoryPairedWithLeft:[self brewStoryInfoTileWithTitle:@"Temp" pouraValue:_brew.waterTemperature ? [NSString stringWithFormat:@"%@C", _brew.waterTemperature] : @"-" pouraSymbol:@"thermometer"] right:[self brewStoryInfoTileWithTitle:@"Time" pouraValue:_brew.brewTimeSeconds ? [NSString stringWithFormat:@"%@s", _brew.brewTimeSeconds] : @"-" pouraSymbol:@"timer"]]];
    [content addArrangedSubview:[self brewStoryInfoTileWithTitle:@"Grinder Setting" pouraValue:PouraCupText(_brew.grinderSetting) pouraSymbol:@"gearshape.fill"]];
    return [self brewStoryPanelWithNumber:@"01" pouraTitle:@"Recipe" pouraCaption:@"The numbers behind this cup." pouraContent:content];
}
- (UIView *)brewStoryNotesPanel {
    UIStackView *content = PouraStoryStack(12);
    [content addArrangedSubview:[self brewStoryInfoTileWithTitle:@"What did you adjust?" pouraValue:PouraCupText(_brew.adjustmentNote) pouraSymbol:@"slider.horizontal.3"]];
    [content addArrangedSubview:[self brewStoryInfoTileWithTitle:@"How did it taste?" pouraValue:PouraCupText(_brew.tasteNote) pouraSymbol:@"text.bubble.fill"]];
    [content addArrangedSubview:_media.aromaPersistence];
    [content addArrangedSubview:_media.opticalClarity];
    [content addArrangedSubview:[self brewStoryInfoTileWithTitle:@"What would you change next time?" pouraValue:PouraCupText(_brew.nextAdjustment) pouraSymbol:@"arrow.triangle.2.circlepath"]];
    return [self brewStoryPanelWithNumber:@"02" pouraTitle:@"Notes" pouraCaption:@"The clue for the next pour." pouraContent:content];
}
- (UIView *)brewStoryTastePanel {
    UIStackView *content = PouraStoryStack(12);
    [content addArrangedSubview:[self brewStoryPairedWithLeft:[self brewStoryScoreTile:@"Acidity" pouraValue:_brew.acidity] right:[self brewStoryScoreTile:@"Sweetness" pouraValue:_brew.sweetness]]];
    [content addArrangedSubview:[self brewStoryPairedWithLeft:[self brewStoryScoreTile:@"Bitterness" pouraValue:_brew.bitterness] right:[self brewStoryScoreTile:@"Body" pouraValue:_brew.body]]];
    [content addArrangedSubview:[self brewStoryPairedWithLeft:[self brewStoryScoreTile:@"Clarity" pouraValue:_brew.clarity] right:[self brewStoryScoreTile:@"Finish" pouraValue:_brew.finish]]];
    return [self brewStoryPanelWithNumber:@"03" pouraTitle:@"Taste Shape" pouraCaption:@"A quick read of this cup." pouraContent:content];
}
- (UIView *)brewStoryFlavorPanel {
    UIStackView *content = PouraStoryStack(12);
    [content addArrangedSubview:[self brewStoryInfoTileWithTitle:@"Flavor Tags" pouraValue:PouraCupText(_brew.flavorTags) pouraSymbol:@"tag.fill"]];
    [content addArrangedSubview:[self brewStoryInfoTileWithTitle:@"Rating" pouraValue:[NSString stringWithFormat:@"%@/5", _brew.rating ?: @0] pouraSymbol:@"star.fill"]];
    return [self brewStoryPanelWithNumber:@"04" pouraTitle:@"Taste Memory" pouraCaption:@"What this Brew Try should remember." pouraContent:content];
}
- (UIView *)brewStoryActionPanel {
    UIStackView *content = PouraStoryStack(12);
    NSString *bestText = _brew.isFavorite.boolValue ? @"Marked as Best Cup" : @"Not marked yet";
    [content addArrangedSubview:[self brewStoryInfoTileWithTitle:@"Best Cup" pouraValue:bestText pouraSymbol:@"heart.fill"]];
    UIButton *best = [PouraTheme pouraPillButtonWithTitle:_brew.isFavorite.boolValue ? @"Remove Best Cup" : @"Mark Best Cup" systemImage:@"heart.fill"];
    [best addTarget:self action:@selector(toggleBest) forControlEvents:UIControlEventTouchUpInside];
    UIButton *delete = [PouraTheme pouraPillButtonWithTitle:@"Delete Brew Try" systemImage:@"trash"];
    [delete setTitleColor:UIColor.systemRedColor forState:UIControlStateNormal];
    delete.tintColor = UIColor.systemRedColor;
    [delete addTarget:self action:@selector(confirmDelete) forControlEvents:UIControlEventTouchUpInside];
    [content addArrangedSubview:best];
    [content addArrangedSubview:delete];
    return [self brewStoryPanelWithNumber:@"05" pouraTitle:@"Keep or clear" pouraCaption:@"Manage this brew note." pouraContent:content];
}
- (UIView *)brewStoryPanelWithNumber:(NSString *)number pouraTitle:(NSString *)title pouraCaption:(NSString *)caption pouraContent:(UIView *)content {
    UIView *panel = [[UIView alloc] init];
    panel.translatesAutoresizingMaskIntoConstraints = NO;
    [PouraTheme pouraStyleStoryCard:panel];
    UILabel *numberLabel = [PouraTheme pouraLabelWithText:number font:[UIFont systemFontOfSize:14 weight:UIFontWeightBold] color:[PouraTheme pouraCoffeeBrown]];
    numberLabel.textAlignment = NSTextAlignmentCenter;
    numberLabel.backgroundColor = [PouraTheme pouraCoffeeWashColor];
    numberLabel.layer.cornerRadius = 15;
    numberLabel.layer.masksToBounds = YES;
    UILabel *titleLabel = [PouraTheme pouraLabelWithText:title font:[UIFont systemFontOfSize:24 weight:UIFontWeightBold] color:UIColor.labelColor];
    UILabel *captionLabel = [PouraTheme pouraLabelWithText:caption font:[UIFont systemFontOfSize:14 weight:UIFontWeightMedium] color:UIColor.secondaryLabelColor];
    UIStackView *copy = PouraStoryStack(3);
    [copy addArrangedSubview:titleLabel];
    [copy addArrangedSubview:captionLabel];
    UIStackView *head = [[UIStackView alloc] initWithArrangedSubviews:@[numberLabel, copy]];
    head.translatesAutoresizingMaskIntoConstraints = NO;
    head.axis = UILayoutConstraintAxisHorizontal;
    head.spacing = 12;
    head.alignment = UIStackViewAlignmentTop;
    UIStackView *stack = PouraStoryStack(18);
    [stack addArrangedSubview:head];
    [stack addArrangedSubview:content];
    [panel addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [numberLabel.widthAnchor constraintEqualToConstant:36],
        [numberLabel.heightAnchor constraintEqualToConstant:30],
        [stack.topAnchor constraintEqualToAnchor:panel.topAnchor constant:20],
        [stack.leadingAnchor constraintEqualToAnchor:panel.leadingAnchor constant:18],
        [stack.trailingAnchor constraintEqualToAnchor:panel.trailingAnchor constant:-18],
        [stack.bottomAnchor constraintEqualToAnchor:panel.bottomAnchor constant:-20]
    ]];
    return panel;
}
- (UIView *)brewStoryInfoTileWithTitle:(NSString *)title pouraValue:(NSString *)value pouraSymbol:(NSString *)symbol {
    UIView *tile = [[UIView alloc] init];
    tile.translatesAutoresizingMaskIntoConstraints = NO;
    tile.backgroundColor = [self brewStoryTint];
    tile.layer.cornerRadius = 18;
    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:symbol]];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.tintColor = [PouraTheme pouraCoffeeBrown];
    UILabel *titleLabel = [PouraTheme pouraLabelWithText:title font:[UIFont systemFontOfSize:12 weight:UIFontWeightBold] color:UIColor.secondaryLabelColor];
    UIStackView *top = [[UIStackView alloc] initWithArrangedSubviews:@[icon, titleLabel]];
    top.translatesAutoresizingMaskIntoConstraints = NO;
    top.axis = UILayoutConstraintAxisHorizontal;
    top.spacing = 8;
    top.alignment = UIStackViewAlignmentCenter;
    UILabel *valueLabel = [PouraTheme pouraLabelWithText:value font:[UIFont systemFontOfSize:18 weight:UIFontWeightSemibold] color:UIColor.labelColor];
    UIStackView *stack = PouraStoryStack(9);
    [stack addArrangedSubview:top];
    [stack addArrangedSubview:valueLabel];
    [tile addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [icon.widthAnchor constraintEqualToConstant:18],
        [icon.heightAnchor constraintEqualToConstant:18],
        [stack.topAnchor constraintEqualToAnchor:tile.topAnchor constant:15],
        [stack.leadingAnchor constraintEqualToAnchor:tile.leadingAnchor constant:15],
        [stack.trailingAnchor constraintEqualToAnchor:tile.trailingAnchor constant:-15],
        [stack.bottomAnchor constraintEqualToAnchor:tile.bottomAnchor constant:-15]
    ]];
    return tile;
}
- (UIView *)brewStoryScoreTile:(NSString *)title pouraValue:(NSNumber *)value {
    return [self brewStoryInfoTileWithTitle:title pouraValue:value.integerValue > 0 ? [NSString stringWithFormat:@"%@/5", value] : @"-" pouraSymbol:@"circle.grid.2x2.fill"];
}
- (UIView *)brewStoryPairedWithLeft:(UIView *)left right:(UIView *)right {
    UIStackView *row = [[UIStackView alloc] initWithArrangedSubviews:@[left, right]];
    row.translatesAutoresizingMaskIntoConstraints = NO;
    row.axis = UILayoutConstraintAxisHorizontal;
    row.spacing = 12;
    row.distribution = UIStackViewDistributionFillEqually;
    return row;
}
- (UIView *)brewStoryChip:(NSString *)text pouraSymbol:(NSString *)symbol {
    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:symbol]];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.tintColor = [PouraTheme pouraCoffeeBrown];
    UILabel *label = [PouraTheme pouraLabelWithText:text font:[UIFont systemFontOfSize:12 weight:UIFontWeightBold] color:[PouraTheme pouraCoffeeBrown]];
    label.numberOfLines = 1;
    label.lineBreakMode = NSLineBreakByClipping;
    [label setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    [label setContentCompressionResistancePriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    UIStackView *chip = [[UIStackView alloc] initWithArrangedSubviews:@[icon, label]];
    chip.translatesAutoresizingMaskIntoConstraints = NO;
    chip.axis = UILayoutConstraintAxisHorizontal;
    chip.spacing = 5;
    chip.alignment = UIStackViewAlignmentCenter;
    chip.backgroundColor = [PouraTheme pouraCoffeeWashColor];
    chip.layer.cornerRadius = 14;
    chip.layer.masksToBounds = YES;
    chip.layoutMargins = UIEdgeInsetsMake(7, 9, 7, 9);
    chip.layoutMarginsRelativeArrangement = YES;
    [chip setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    [chip setContentCompressionResistancePriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    [NSLayoutConstraint activateConstraints:@[
        [icon.widthAnchor constraintEqualToConstant:13],
        [icon.heightAnchor constraintEqualToConstant:13]
    ]];
    return chip;
}
- (void)toggleBest { [[PouraBrewJournal sharedJournal] toggleBestCupForBrewTry:_brew]; [self.tableView reloadData]; }
- (void)confirmDelete {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Delete Brew Try?" message:@"This Brew Note will be removed from your local journal." preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"Delete" style:UIAlertActionStyleDestructive handler:^(__unused UIAlertAction *action) { [[PouraBrewJournal sharedJournal] discardBrewTry:self->_brew]; [self.navigationController popViewControllerAnimated:YES]; }]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [_media crispFinish];
}

@end

@implementation PouraTasteProfileController {
    UIStackView *_stack;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Taste";
    self.navigationItem.title = @"My Profile";
    self.navigationItem.largeTitleDisplayMode = UINavigationItemLargeTitleDisplayModeNever;
    self.view.backgroundColor = [PouraTheme pouraCanvasColor];
    UIScrollView *scroll = [UIScrollView new]; scroll.translatesAutoresizingMaskIntoConstraints = NO;
    scroll.showsVerticalScrollIndicator = NO;
    _stack = PouraStoryStack(14);
    [self.view addSubview:scroll]; [scroll addSubview:_stack];
    [NSLayoutConstraint activateConstraints:@[
        [scroll.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor], [scroll.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor], [scroll.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor], [scroll.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [_stack.heightAnchor constraintGreaterThanOrEqualToAnchor:self.view.safeAreaLayoutGuide.heightAnchor constant:-40],
        [_stack.topAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.topAnchor constant:10], [_stack.leadingAnchor constraintEqualToAnchor:scroll.frameLayoutGuide.leadingAnchor constant:12], [_stack.trailingAnchor constraintEqualToAnchor:scroll.frameLayoutGuide.trailingAnchor constant:-12], [_stack.bottomAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.bottomAnchor constant:-30]
    ]];
}

- (void)viewWillAppear:(BOOL)animated {
    [self.navigationController.navigationBar setPrefersLargeTitles:NO];
    self.navigationItem.largeTitleDisplayMode = UINavigationItemLargeTitleDisplayModeNever;
    [super viewWillAppear:animated];
    [self refreshTaste];
}
- (void)refreshTaste {
    for (UIView *view in _stack.arrangedSubviews) { [_stack removeArrangedSubview:view]; [view removeFromSuperview]; }
    [_stack addArrangedSubview:[cuppingTable waterBatchLabel]];
    [self addTasteSummary];
    [_stack addArrangedSubview:[self tasteLocalDataEntryCard]];
    UIView *spacer = [UIView new];
    [_stack addArrangedSubview:spacer];
    [spacer.heightAnchor constraintGreaterThanOrEqualToConstant:0].active = YES;
    [_stack setCustomSpacing:0 afterView:spacer];
    [_stack addArrangedSubview:[cuppingTable variableTemperatureDial:self]];
}
- (void)addTasteSummary {
    NSArray<BrewTry *> *brews = [[PouraBrewJournal sharedJournal] allBrewTriesSortedByRating:NO];
    if (brews.count == 0) {
        [_stack addArrangedSubview:[self tasteEmptyCard]];
        return;
    }
    double rating = 0, acidity = 0, sweetness = 0, bitterness = 0, body = 0, clarity = 0, finish = 0;
    NSUInteger ratingCount = 0, acidityCount = 0, sweetnessCount = 0, bitternessCount = 0, bodyCount = 0, clarityCount = 0, finishCount = 0;
    NSMutableDictionary *beans = [NSMutableDictionary dictionary], *methods = [NSMutableDictionary dictionary], *tags = [NSMutableDictionary dictionary];
    for (BrewTry *brew in brews) {
        if (brew.rating.integerValue > 0) { rating += brew.rating.doubleValue; ratingCount += 1; }
        if (brew.acidity.integerValue > 0) { acidity += brew.acidity.doubleValue; acidityCount += 1; }
        if (brew.sweetness.integerValue > 0) { sweetness += brew.sweetness.doubleValue; sweetnessCount += 1; }
        if (brew.bitterness.integerValue > 0) { bitterness += brew.bitterness.doubleValue; bitternessCount += 1; }
        if (brew.body.integerValue > 0) { body += brew.body.doubleValue; bodyCount += 1; }
        if (brew.clarity.integerValue > 0) { clarity += brew.clarity.doubleValue; clarityCount += 1; }
        if (brew.finish.integerValue > 0) { finish += brew.finish.doubleValue; finishCount += 1; }
        if (brew.beanName) { beans[brew.beanName] = @([beans[brew.beanName] integerValue] + 1); }
        if (brew.method) { methods[brew.method] = @([methods[brew.method] integerValue] + 1); }
        for (NSString *tag in [brew.flavorTags componentsSeparatedByString:@","]) {
            NSString *clean = [tag stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
            if (clean.length) { tags[clean] = @([tags[clean] integerValue] + 1); }
        }
    }
    NSInteger count = brews.count;
    NSString *averageRating = ratingCount ? [NSString stringWithFormat:@"%.1f", rating / ratingCount] : @"-";
    [_stack addArrangedSubview:[self tasteHeroCardWithCount:count average:averageRating favoriteBean:[self topTasteKeyFromPouraCounts:beans]]];
    [_stack addArrangedSubview:[self tastePreferencePanelWithBean:[self topTasteKeyFromPouraCounts:beans] method:[self topTasteKeyFromPouraCounts:methods] tags:[self topFlavorRibbonFromPouraCounts:tags]]];
    [_stack addArrangedSubview:[self tasteDimensionPanelWithAcidity:acidityCount ? acidity / acidityCount : 0 sweetness:sweetnessCount ? sweetness / sweetnessCount : 0 bitterness:bitternessCount ? bitterness / bitternessCount : 0 body:bodyCount ? body / bodyCount : 0 clarity:clarityCount ? clarity / clarityCount : 0 finish:finishCount ? finish / finishCount : 0]];
}
- (void)addPouraTasteMetric:(NSString *)pouraMetricTitle pouraMetricValue:(NSString *)pouraMetricValue { PouraTasteMetricCard *card = [PouraTasteMetricCard new]; [card shapeMetricWithTitle:pouraMetricTitle pouraMetricValue:pouraMetricValue]; [_stack addArrangedSubview:card]; }
- (UIView *)tasteEmptyCard {
    UIView *card = [[UIView alloc] init];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    [PouraTheme pouraStyleStoryCard:card];
    UILabel *title = [PouraTheme pouraLabelWithText:@"No Taste Profile Yet" font:[UIFont systemFontOfSize:24 weight:UIFontWeightBold] color:UIColor.labelColor];
    UILabel *body = [PouraTheme pouraLabelWithText:@"Your Taste Profile will grow as you record more Brew Tries." font:[UIFont systemFontOfSize:15 weight:UIFontWeightMedium] color:UIColor.secondaryLabelColor];
    UIStackView *stack = PouraStoryStack(8);
    [stack addArrangedSubview:title];
    [stack addArrangedSubview:body];
    [card addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [stack.topAnchor constraintEqualToAnchor:card.topAnchor constant:22],
        [stack.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:20],
        [stack.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-20],
        [stack.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-22]
    ]];
    return card;
}
- (UIView *)tasteHeroCardWithCount:(NSInteger)count average:(NSString *)average favoriteBean:(NSString *)favoriteBean {
    UIView *card = [[UIView alloc] init];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    [PouraTheme pouraStyleStoryCard:card];
    UIView *iconWrap = [[UIView alloc] init];
    iconWrap.translatesAutoresizingMaskIntoConstraints = NO;
    iconWrap.backgroundColor = [PouraTheme pouraCoffeeWashColor];
    iconWrap.layer.cornerRadius = 30;
    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"chart.bar.fill"]];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.tintColor = [PouraTheme pouraCoffeeBrown];
    [iconWrap addSubview:icon];
    UILabel *title = [PouraTheme pouraLabelWithText:@"Taste Profile" font:[UIFont systemFontOfSize:29 weight:UIFontWeightBold] color:UIColor.labelColor];
    UILabel *caption = [PouraTheme pouraLabelWithText:favoriteBean font:[UIFont systemFontOfSize:15 weight:UIFontWeightMedium] color:UIColor.secondaryLabelColor];
    UIStackView *copy = PouraStoryStack(5);
    [copy addArrangedSubview:title];
    [copy addArrangedSubview:caption];
    UIStackView *stats = [[UIStackView alloc] initWithArrangedSubviews:@[
        [self tasteStatTileWithPouraValue:[NSString stringWithFormat:@"%ld", (long)count] pouraLabel:@"Brews"],
        [self tasteStatTileWithPouraValue:average pouraLabel:@"Avg Rating"]
    ]];
    stats.translatesAutoresizingMaskIntoConstraints = NO;
    stats.axis = UILayoutConstraintAxisHorizontal;
    stats.spacing = 10;
    stats.distribution = UIStackViewDistributionFillEqually;
    UIStackView *top = [[UIStackView alloc] initWithArrangedSubviews:@[iconWrap, copy]];
    top.translatesAutoresizingMaskIntoConstraints = NO;
    top.axis = UILayoutConstraintAxisHorizontal;
    top.spacing = 15;
    top.alignment = UIStackViewAlignmentTop;
    UIStackView *stack = PouraStoryStack(18);
    [stack addArrangedSubview:top];
    [stack addArrangedSubview:stats];
    [card addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [iconWrap.widthAnchor constraintEqualToConstant:60],
        [iconWrap.heightAnchor constraintEqualToConstant:60],
        [icon.widthAnchor constraintEqualToConstant:25],
        [icon.heightAnchor constraintEqualToConstant:25],
        [icon.centerXAnchor constraintEqualToAnchor:iconWrap.centerXAnchor],
        [icon.centerYAnchor constraintEqualToAnchor:iconWrap.centerYAnchor],
        [stack.topAnchor constraintEqualToAnchor:card.topAnchor constant:22],
        [stack.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:20],
        [stack.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-20],
        [stack.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-22]
    ]];
    return card;
}
- (UIView *)tastePreferencePanelWithBean:(NSString *)bean method:(NSString *)method tags:(NSString *)tags {
    UIStackView *content = PouraStoryStack(12);
    [content addArrangedSubview:[self tasteInfoTileWithTitle:@"Favorite Bean" pouraValue:bean pouraSymbol:@"leaf.fill"]];
    [content addArrangedSubview:[self tasteInfoTileWithTitle:@"Most Used Method" pouraValue:method pouraSymbol:@"cup.and.saucer.fill"]];
    [content addArrangedSubview:[self tasteInfoTileWithTitle:@"Top Flavor Tags" pouraValue:tags pouraSymbol:@"tag.fill"]];
    return [self tastePanelWithNumber:@"01" pouraTitle:@"Preferences" pouraCaption:@"" pouraContent:content];
}
- (UIView *)tasteDimensionPanelWithAcidity:(double)acidity sweetness:(double)sweetness bitterness:(double)bitterness body:(double)body clarity:(double)clarity finish:(double)finish {
    UIStackView *content = PouraStoryStack(12);
    [content addArrangedSubview:[self tastePairedWithLeft:[self tasteScoreTile:@"Acidity" pouraValue:acidity] right:[self tasteScoreTile:@"Sweetness" pouraValue:sweetness]]];
    [content addArrangedSubview:[self tastePairedWithLeft:[self tasteScoreTile:@"Bitterness" pouraValue:bitterness] right:[self tasteScoreTile:@"Body" pouraValue:body]]];
    [content addArrangedSubview:[self tastePairedWithLeft:[self tasteScoreTile:@"Clarity" pouraValue:clarity] right:[self tasteScoreTile:@"Finish" pouraValue:finish]]];
    return [self tastePanelWithNumber:@"02" pouraTitle:@"Taste Shape" pouraCaption:@"" pouraContent:content];
}
- (UIView *)tasteLocalDataEntryCard {
    return [self tasteNavigationEntryCardWithTitle:@"Settings" pouraCaption:@"Privacy Policy, About Poura, and Clear All Data." pouraSymbol:@"gearshape.fill" action:@selector(openLocalDataSettings)];
}
- (UIView *)tasteNavigationEntryCardWithTitle:(NSString *)title pouraCaption:(NSString *)caption pouraSymbol:(NSString *)symbol action:(SEL)action {
    UIView *card = [[UIView alloc] init];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    [PouraTheme pouraStyleStoryCard:card];

    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:symbol]];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.tintColor = [PouraTheme pouraCoffeeBrown];
    icon.contentMode = UIViewContentModeScaleAspectFit;

    UILabel *titleLabel = [PouraTheme pouraLabelWithText:title font:[UIFont systemFontOfSize:18 weight:UIFontWeightBold] color:UIColor.labelColor];
    UILabel *captionLabel = [PouraTheme pouraLabelWithText:caption font:[UIFont systemFontOfSize:13 weight:UIFontWeightMedium] color:UIColor.secondaryLabelColor];
    UIStackView *copy = PouraStoryStack(3);
    [copy addArrangedSubview:titleLabel];
    [copy addArrangedSubview:captionLabel];

    UIImageView *chevron = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"chevron.right"]];
    chevron.translatesAutoresizingMaskIntoConstraints = NO;
    chevron.tintColor = [PouraTheme pouraCoffeeBrown];

    UIStackView *row = [[UIStackView alloc] initWithArrangedSubviews:@[icon, copy, chevron]];
    row.translatesAutoresizingMaskIntoConstraints = NO;
    row.axis = UILayoutConstraintAxisHorizontal;
    row.spacing = 13;
    row.alignment = UIStackViewAlignmentCenter;
    [card addSubview:row];
    [NSLayoutConstraint activateConstraints:@[
        [icon.widthAnchor constraintEqualToConstant:26],
        [icon.heightAnchor constraintEqualToConstant:26],
        [chevron.widthAnchor constraintEqualToConstant:12],
        [chevron.heightAnchor constraintEqualToConstant:18],
        [row.topAnchor constraintEqualToAnchor:card.topAnchor constant:17],
        [row.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:18],
        [row.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-18],
        [row.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-17]
    ]];
    card.userInteractionEnabled = YES;
    [card addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:action]];
    return card;
}
- (void)openLocalDataSettings {
    [self.navigationController pushViewController:[PouraLocalDataStewardController new] animated:YES];
}
- (UIView *)tastePanelWithNumber:(NSString *)number pouraTitle:(NSString *)title pouraCaption:(NSString *)caption pouraContent:(UIView *)content {
    UIView *panel = [[UIView alloc] init];
    panel.translatesAutoresizingMaskIntoConstraints = NO;
    [PouraTheme pouraStyleStoryCard:panel];
    UILabel *numberLabel = [PouraTheme pouraLabelWithText:number font:[UIFont systemFontOfSize:14 weight:UIFontWeightBold] color:[PouraTheme pouraCoffeeBrown]];
    numberLabel.textAlignment = NSTextAlignmentCenter;
    numberLabel.backgroundColor = [PouraTheme pouraCoffeeWashColor];
    numberLabel.layer.cornerRadius = 15;
    numberLabel.layer.masksToBounds = YES;
    UILabel *titleLabel = [PouraTheme pouraLabelWithText:title font:[UIFont systemFontOfSize:24 weight:UIFontWeightBold] color:UIColor.labelColor];
    UILabel *captionLabel = [PouraTheme pouraLabelWithText:caption font:[UIFont systemFontOfSize:14 weight:UIFontWeightMedium] color:UIColor.secondaryLabelColor];
    UIStackView *copy = PouraStoryStack(3);
    [copy addArrangedSubview:titleLabel];
    if (caption.length) {
        [copy addArrangedSubview:captionLabel];
    }
    UIStackView *head = [[UIStackView alloc] initWithArrangedSubviews:@[numberLabel, copy]];
    head.translatesAutoresizingMaskIntoConstraints = NO;
    head.axis = UILayoutConstraintAxisHorizontal;
    head.spacing = 12;
    head.alignment = UIStackViewAlignmentTop;
    UIStackView *stack = PouraStoryStack(18);
    [stack addArrangedSubview:head];
    [stack addArrangedSubview:content];
    [panel addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [numberLabel.widthAnchor constraintEqualToConstant:36],
        [numberLabel.heightAnchor constraintEqualToConstant:30],
        [stack.topAnchor constraintEqualToAnchor:panel.topAnchor constant:20],
        [stack.leadingAnchor constraintEqualToAnchor:panel.leadingAnchor constant:18],
        [stack.trailingAnchor constraintEqualToAnchor:panel.trailingAnchor constant:-18],
        [stack.bottomAnchor constraintEqualToAnchor:panel.bottomAnchor constant:-20]
    ]];
    return panel;
}
- (UIView *)tasteInfoTileWithTitle:(NSString *)title pouraValue:(NSString *)value pouraSymbol:(NSString *)symbol {
    UIView *tile = [[UIView alloc] init];
    tile.translatesAutoresizingMaskIntoConstraints = NO;
    tile.backgroundColor = [self tasteTint];
    tile.layer.cornerRadius = 18;
    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:symbol]];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.tintColor = [PouraTheme pouraCoffeeBrown];
    UILabel *titleLabel = [PouraTheme pouraLabelWithText:title font:[UIFont systemFontOfSize:12 weight:UIFontWeightBold] color:UIColor.secondaryLabelColor];
    UIStackView *top = [[UIStackView alloc] initWithArrangedSubviews:@[icon, titleLabel]];
    top.translatesAutoresizingMaskIntoConstraints = NO;
    top.axis = UILayoutConstraintAxisHorizontal;
    top.spacing = 8;
    top.alignment = UIStackViewAlignmentCenter;
    UILabel *valueLabel = [PouraTheme pouraLabelWithText:value font:[UIFont systemFontOfSize:18 weight:UIFontWeightSemibold] color:UIColor.labelColor];
    UIStackView *stack = PouraStoryStack(9);
    [stack addArrangedSubview:top];
    [stack addArrangedSubview:valueLabel];
    [tile addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [icon.widthAnchor constraintEqualToConstant:18],
        [icon.heightAnchor constraintEqualToConstant:18],
        [stack.topAnchor constraintEqualToAnchor:tile.topAnchor constant:15],
        [stack.leadingAnchor constraintEqualToAnchor:tile.leadingAnchor constant:15],
        [stack.trailingAnchor constraintEqualToAnchor:tile.trailingAnchor constant:-15],
        [stack.bottomAnchor constraintEqualToAnchor:tile.bottomAnchor constant:-15]
    ]];
    return tile;
}
- (UIView *)tasteScoreTile:(NSString *)title pouraValue:(double)value {
    return [self tasteInfoTileWithTitle:title pouraValue:value > 0 ? [NSString stringWithFormat:@"%.1f/5", value] : @"-" pouraSymbol:@"circle.grid.2x2.fill"];
}
- (UIView *)tasteStatTileWithPouraValue:(NSString *)value pouraLabel:(NSString *)label {
    UIView *tile = [[UIView alloc] init];
    tile.translatesAutoresizingMaskIntoConstraints = NO;
    tile.backgroundColor = [PouraTheme pouraParchmentColor];
    tile.layer.cornerRadius = 16;
    UILabel *valueLabel = [PouraTheme pouraLabelWithText:value font:[UIFont systemFontOfSize:22 weight:UIFontWeightBold] color:UIColor.labelColor];
    valueLabel.textAlignment = NSTextAlignmentCenter;
    UILabel *labelView = [PouraTheme pouraLabelWithText:label font:[UIFont systemFontOfSize:11 weight:UIFontWeightBold] color:UIColor.secondaryLabelColor];
    labelView.textAlignment = NSTextAlignmentCenter;
    UIStackView *stack = PouraStoryStack(4);
    [stack addArrangedSubview:valueLabel];
    [stack addArrangedSubview:labelView];
    [tile addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [tile.heightAnchor constraintGreaterThanOrEqualToConstant:72],
        [stack.centerYAnchor constraintEqualToAnchor:tile.centerYAnchor],
        [stack.leadingAnchor constraintEqualToAnchor:tile.leadingAnchor constant:8],
        [stack.trailingAnchor constraintEqualToAnchor:tile.trailingAnchor constant:-8]
    ]];
    return tile;
}
- (UIView *)tastePairedWithLeft:(UIView *)left right:(UIView *)right {
    UIStackView *row = [[UIStackView alloc] initWithArrangedSubviews:@[left, right]];
    row.translatesAutoresizingMaskIntoConstraints = NO;
    row.axis = UILayoutConstraintAxisHorizontal;
    row.spacing = 12;
    row.distribution = UIStackViewDistributionFillEqually;
    return row;
}
- (UIColor *)tasteTint {
    return [UIColor colorWithDynamicProvider:^UIColor *(UITraitCollection *traitCollection) {
        if (traitCollection.userInterfaceStyle == UIUserInterfaceStyleDark) {
            return [UIColor colorWithRed:0.20 green:0.165 blue:0.13 alpha:1.0];
        }
        return [UIColor colorWithRed:0.985 green:0.94 blue:0.84 alpha:1.0];
    }];
}
- (NSString *)topTasteKeyFromPouraCounts:(NSDictionary *)pouraCounts { NSString *pouraBest = @"-"; NSInteger pouraScore = 0; for (NSString *pouraKey in pouraCounts) { if ([pouraCounts[pouraKey] integerValue] > pouraScore) { pouraScore = [pouraCounts[pouraKey] integerValue]; pouraBest = pouraKey; } } return pouraBest; }
- (NSString *)topFlavorRibbonFromPouraCounts:(NSDictionary *)pouraCounts {
    NSArray *pouraKeys = [pouraCounts keysSortedByValueUsingComparator:^NSComparisonResult(NSNumber *pouraLeftCount, NSNumber *pouraRightCount) { return [pouraRightCount compare:pouraLeftCount]; }];
    if (pouraKeys.count == 0) { return @"-"; }
    return [[pouraKeys subarrayWithRange:NSMakeRange(0, MIN(3, pouraKeys.count))] componentsJoinedByString:@", "];
}

@end

@implementation PouraLocalDataStewardController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Settings";
    self.navigationItem.largeTitleDisplayMode = UINavigationItemLargeTitleDisplayModeNever;
    self.view.backgroundColor = [PouraTheme pouraCanvasColor];

    UIScrollView *scroll = [[UIScrollView alloc] init];
    scroll.translatesAutoresizingMaskIntoConstraints = NO;
    scroll.showsVerticalScrollIndicator = NO;
    UIStackView *stack = PouraStoryStack(14);
    [self.view addSubview:scroll];
    [scroll addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [scroll.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor],
        [scroll.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [scroll.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [scroll.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [stack.topAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.topAnchor constant:14],
        [stack.leadingAnchor constraintEqualToAnchor:scroll.frameLayoutGuide.leadingAnchor constant:12],
        [stack.trailingAnchor constraintEqualToAnchor:scroll.frameLayoutGuide.trailingAnchor constant:-12],
        [stack.bottomAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.bottomAnchor constant:-28]
    ]];

    [stack addArrangedSubview:[self localDataHeroCard]];
    [stack addArrangedSubview:[self localDataPrivacyEntryCard]];
    [stack addArrangedSubview:[self localDataAboutEntryCard]];
    [stack addArrangedSubview:[self localDataClearPanel]];
}

- (UIView *)localDataHeroCard {
    UIView *card = [[UIView alloc] init];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    [PouraTheme pouraStyleStoryCard:card];

    UIView *iconWrap = [[UIView alloc] init];
    iconWrap.translatesAutoresizingMaskIntoConstraints = NO;
    iconWrap.backgroundColor = [PouraTheme pouraCoffeeWashColor];
    iconWrap.layer.cornerRadius = 30;
    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"externaldrive.fill"]];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.tintColor = [PouraTheme pouraCoffeeBrown];
    [iconWrap addSubview:icon];

    UILabel *title = [PouraTheme pouraLabelWithText:@"Settings" font:[UIFont systemFontOfSize:30 weight:UIFontWeightBold] color:UIColor.labelColor];
    UILabel *body = [PouraTheme pouraLabelWithText:@"Manage Poura, read the Privacy Policy, and clear local brew data." font:[UIFont systemFontOfSize:16 weight:UIFontWeightMedium] color:UIColor.secondaryLabelColor];
    UIStackView *copy = PouraStoryStack(6);
    [copy addArrangedSubview:title];
    [copy addArrangedSubview:body];

    UIStackView *row = [[UIStackView alloc] initWithArrangedSubviews:@[iconWrap, copy]];
    row.translatesAutoresizingMaskIntoConstraints = NO;
    row.axis = UILayoutConstraintAxisHorizontal;
    row.spacing = 15;
    row.alignment = UIStackViewAlignmentTop;
    [card addSubview:row];
    [NSLayoutConstraint activateConstraints:@[
        [iconWrap.widthAnchor constraintEqualToConstant:60],
        [iconWrap.heightAnchor constraintEqualToConstant:60],
        [icon.widthAnchor constraintEqualToConstant:26],
        [icon.heightAnchor constraintEqualToConstant:26],
        [icon.centerXAnchor constraintEqualToAnchor:iconWrap.centerXAnchor],
        [icon.centerYAnchor constraintEqualToAnchor:iconWrap.centerYAnchor],
        [row.topAnchor constraintEqualToAnchor:card.topAnchor constant:22],
        [row.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:20],
        [row.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-20],
        [row.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-22]
    ]];
    return card;
}

- (UIView *)localDataPrivacyEntryCard {
    UIView *card = [[UIView alloc] init];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    [PouraTheme pouraStyleStoryCard:card];

    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"lock.shield.fill"]];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.tintColor = [PouraTheme pouraCoffeeBrown];
    icon.contentMode = UIViewContentModeScaleAspectFit;

    UILabel *titleLabel = [PouraTheme pouraLabelWithText:@"Privacy Policy" font:[UIFont systemFontOfSize:20 weight:UIFontWeightBold] color:UIColor.labelColor];
    UILabel *bodyLabel = [PouraTheme pouraLabelWithText:@"How Poura keeps your Brew Notes on this device." font:[UIFont systemFontOfSize:14 weight:UIFontWeightMedium] color:UIColor.secondaryLabelColor];
    UIStackView *copy = PouraStoryStack(4);
    [copy addArrangedSubview:titleLabel];
    [copy addArrangedSubview:bodyLabel];

    UIImageView *chevron = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"chevron.right"]];
    chevron.translatesAutoresizingMaskIntoConstraints = NO;
    chevron.tintColor = [PouraTheme pouraCoffeeBrown];

    UIStackView *row = [[UIStackView alloc] initWithArrangedSubviews:@[icon, copy, chevron]];
    row.translatesAutoresizingMaskIntoConstraints = NO;
    row.axis = UILayoutConstraintAxisHorizontal;
    row.spacing = 14;
    row.alignment = UIStackViewAlignmentCenter;
    [card addSubview:row];
    [NSLayoutConstraint activateConstraints:@[
        [icon.widthAnchor constraintEqualToConstant:26],
        [icon.heightAnchor constraintEqualToConstant:26],
        [chevron.widthAnchor constraintEqualToConstant:12],
        [chevron.heightAnchor constraintEqualToConstant:18],
        [row.topAnchor constraintEqualToAnchor:card.topAnchor constant:18],
        [row.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:18],
        [row.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-18],
        [row.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-18]
    ]];
    card.userInteractionEnabled = YES;
    [card addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(openPrivacyPolicy)]];
    return card;
}

- (UIView *)localDataAboutEntryCard {
    UIView *card = [[UIView alloc] init];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    [PouraTheme pouraStyleStoryCard:card];

    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"info.circle.fill"]];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.tintColor = [PouraTheme pouraCoffeeBrown];
    icon.contentMode = UIViewContentModeScaleAspectFit;

    UILabel *titleLabel = [PouraTheme pouraLabelWithText:@"About Poura" font:[UIFont systemFontOfSize:20 weight:UIFontWeightBold] color:UIColor.labelColor];
    UILabel *bodyLabel = [PouraTheme pouraLabelWithText:@"Brew your own taste." font:[UIFont systemFontOfSize:14 weight:UIFontWeightMedium] color:UIColor.secondaryLabelColor];
    UIStackView *copy = PouraStoryStack(4);
    [copy addArrangedSubview:titleLabel];
    [copy addArrangedSubview:bodyLabel];

    UIImageView *chevron = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"chevron.right"]];
    chevron.translatesAutoresizingMaskIntoConstraints = NO;
    chevron.tintColor = [PouraTheme pouraCoffeeBrown];

    UIStackView *row = [[UIStackView alloc] initWithArrangedSubviews:@[icon, copy, chevron]];
    row.translatesAutoresizingMaskIntoConstraints = NO;
    row.axis = UILayoutConstraintAxisHorizontal;
    row.spacing = 14;
    row.alignment = UIStackViewAlignmentCenter;
    [card addSubview:row];
    [NSLayoutConstraint activateConstraints:@[
        [icon.widthAnchor constraintEqualToConstant:26],
        [icon.heightAnchor constraintEqualToConstant:26],
        [chevron.widthAnchor constraintEqualToConstant:12],
        [chevron.heightAnchor constraintEqualToConstant:18],
        [row.topAnchor constraintEqualToAnchor:card.topAnchor constant:18],
        [row.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:18],
        [row.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-18],
        [row.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-18]
    ]];
    card.userInteractionEnabled = YES;
    [card addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(openAboutPoura)]];
    return card;
}

- (UIView *)localDataPanelWithTitle:(NSString *)title body:(NSString *)body {
    UIView *card = [[UIView alloc] init];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    [PouraTheme pouraStyleStoryCard:card];
    UILabel *titleLabel = [PouraTheme pouraLabelWithText:title font:[UIFont systemFontOfSize:20 weight:UIFontWeightBold] color:UIColor.labelColor];
    UILabel *bodyLabel = [PouraTheme pouraLabelWithText:body font:[UIFont systemFontOfSize:15 weight:UIFontWeightMedium] color:UIColor.secondaryLabelColor];
    UIStackView *stack = PouraStoryStack(8);
    [stack addArrangedSubview:titleLabel];
    [stack addArrangedSubview:bodyLabel];
    [card addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [stack.topAnchor constraintEqualToAnchor:card.topAnchor constant:18],
        [stack.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:18],
        [stack.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-18],
        [stack.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-18]
    ]];
    return card;
}

- (void)openPrivacyPolicy {
    [self.navigationController pushViewController:[PouraPrivacyStewardController new] animated:YES];
}

- (void)openAboutPoura {
    [self.navigationController pushViewController:[PouraAboutCupController new] animated:YES];
}

- (UIView *)localDataClearPanel {
    UIView *card = [[UIView alloc] init];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    [PouraTheme pouraStyleStoryCard:card];

    NSUInteger beanCount = [PouraBeanCellar sharedCellar].allShelfBeans.count;
    NSUInteger brewCount = [[PouraBrewJournal sharedJournal] allBrewTriesSortedByRating:NO].count;
    UILabel *title = [PouraTheme pouraLabelWithText:@"Clear All Data" font:[UIFont systemFontOfSize:20 weight:UIFontWeightBold] color:UIColor.labelColor];
    UILabel *body = [PouraTheme pouraLabelWithText:[NSString stringWithFormat:@"This will delete %lu Coffee Beans and %lu Brew Tries from this account, including their attachments and suggestions. Your Coins will be kept.", (unsigned long)beanCount, (unsigned long)brewCount] font:[UIFont systemFontOfSize:15 weight:UIFontWeightMedium] color:UIColor.secondaryLabelColor];
    UIButton *button = [PouraTheme pouraPillButtonWithTitle:@"Clear All Data" systemImage:@"trash"];
    [button setTitleColor:UIColor.systemRedColor forState:UIControlStateNormal];
    button.tintColor = UIColor.systemRedColor;
    [button addTarget:self action:@selector(confirmClearAllData) forControlEvents:UIControlEventTouchUpInside];

    UIStackView *stack = PouraStoryStack(12);
    [stack addArrangedSubview:title];
    [stack addArrangedSubview:body];
    [stack addArrangedSubview:button];
    [card addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [stack.topAnchor constraintEqualToAnchor:card.topAnchor constant:18],
        [stack.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:18],
        [stack.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-18],
        [stack.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-18]
    ]];
    return card;
}

- (void)confirmClearAllData {
    UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"Clear All Data?" message:@"Delete the beans, brews, photos, voice notes and Coffee Coach suggestions in this account? Your account and Coins will be kept." preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"Clear All Data" style:UIAlertActionStyleDestructive handler:^(__unused UIAlertAction *action) {
        [[PouraBrewJournal sharedJournal] clearPouraLocalJournal];
        [self.navigationController popViewControllerAnimated:YES];
    }]];
    [alert addAction:[UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

@end

@implementation PouraAboutCupController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"About Poura";
    self.navigationItem.largeTitleDisplayMode = UINavigationItemLargeTitleDisplayModeNever;
    self.view.backgroundColor = [PouraTheme pouraCanvasColor];

    UIScrollView *scroll = [[UIScrollView alloc] init];
    scroll.translatesAutoresizingMaskIntoConstraints = NO;
    scroll.showsVerticalScrollIndicator = NO;
    UIStackView *stack = PouraStoryStack(14);
    [self.view addSubview:scroll];
    [scroll addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [scroll.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor],
        [scroll.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [scroll.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [scroll.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [stack.topAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.topAnchor constant:14],
        [stack.leadingAnchor constraintEqualToAnchor:scroll.frameLayoutGuide.leadingAnchor constant:12],
        [stack.trailingAnchor constraintEqualToAnchor:scroll.frameLayoutGuide.trailingAnchor constant:-12],
        [stack.bottomAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.bottomAnchor constant:-28]
    ]];

    [stack addArrangedSubview:[self aboutHeroCard]];
    [stack addArrangedSubview:[self aboutPanelWithTitle:@"Brew your own taste." body:@"Poura is a warm, lightweight local tool for hand-brew coffee lovers. It helps you record Coffee Beans, Brew Tries, taste notes, ratings, and next adjustments, so each cup can teach the next one."]];
    [stack addArrangedSubview:[self aboutPanelWithTitle:@"Made for quiet tuning" body:@"Poura is not a lab notebook or a social feed. It is a personal taste companion for shaping a better cup over time."]];
    [stack addArrangedSubview:[self aboutVersionCard]];
}

- (UIView *)aboutHeroCard {
    UIView *card = [[UIView alloc] init];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    [PouraTheme pouraStyleStoryCard:card];

    UIImageView *logo = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"Poura"]];
    logo.translatesAutoresizingMaskIntoConstraints = NO;
    logo.contentMode = UIViewContentModeScaleAspectFit;

    UILabel *title = [PouraTheme pouraLabelWithText:@"Heepo" font:[UIFont systemFontOfSize:34 weight:UIFontWeightBold] color:UIColor.labelColor];
    title.textAlignment = NSTextAlignmentCenter;
    UILabel *slogan = [PouraTheme pouraLabelWithText:@"Brew your own taste." font:[UIFont systemFontOfSize:17 weight:UIFontWeightSemibold] color:[PouraTheme pouraCoffeeBrown]];
    slogan.textAlignment = NSTextAlignmentCenter;
    UILabel *caption = [PouraTheme pouraLabelWithText:@"记录每一次手冲尝试，找到更接近自己口味的那一杯。" font:[UIFont systemFontOfSize:15 weight:UIFontWeightMedium] color:UIColor.secondaryLabelColor];
    caption.textAlignment = NSTextAlignmentCenter;

    UIStackView *stack = PouraStoryStack(10);
    stack.alignment = UIStackViewAlignmentCenter;
    [stack addArrangedSubview:logo];
    [stack addArrangedSubview:title];
    [stack addArrangedSubview:slogan];
    [stack addArrangedSubview:caption];
    [card addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [logo.widthAnchor constraintEqualToConstant:96],
        [logo.heightAnchor constraintEqualToConstant:96],
        [stack.topAnchor constraintEqualToAnchor:card.topAnchor constant:26],
        [stack.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:22],
        [stack.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-22],
        [stack.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-26]
    ]];
    return card;
}

- (UIView *)aboutPanelWithTitle:(NSString *)title body:(NSString *)body {
    UIView *card = [[UIView alloc] init];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    [PouraTheme pouraStyleStoryCard:card];
    UILabel *titleLabel = [PouraTheme pouraLabelWithText:title font:[UIFont systemFontOfSize:20 weight:UIFontWeightBold] color:UIColor.labelColor];
    UILabel *bodyLabel = [PouraTheme pouraLabelWithText:body font:[UIFont systemFontOfSize:15 weight:UIFontWeightMedium] color:UIColor.secondaryLabelColor];
    UIStackView *stack = PouraStoryStack(8);
    [stack addArrangedSubview:titleLabel];
    [stack addArrangedSubview:bodyLabel];
    [card addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [stack.topAnchor constraintEqualToAnchor:card.topAnchor constant:18],
        [stack.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:18],
        [stack.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-18],
        [stack.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-18]
    ]];
    return card;
}

- (UIView *)aboutVersionCard {
    NSString *version = [NSBundle.mainBundle objectForInfoDictionaryKey:@"CFBundleShortVersionString"] ?: @"1.0";
    NSString *build = [NSBundle.mainBundle objectForInfoDictionaryKey:@"CFBundleVersion"] ?: @"1";
    NSString *body = [NSString stringWithFormat:@"Version %@ (%@)", version, build];
    return [self aboutPanelWithTitle:@"App Version" body:body];
}

@end

@implementation PouraPrivacyStewardController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Privacy Policy";
    self.navigationItem.largeTitleDisplayMode = UINavigationItemLargeTitleDisplayModeNever;
    self.view.backgroundColor = [PouraTheme pouraCanvasColor];

    UIScrollView *scroll = [[UIScrollView alloc] init];
    scroll.translatesAutoresizingMaskIntoConstraints = NO;
    scroll.showsVerticalScrollIndicator = NO;
    UIStackView *stack = PouraStoryStack(14);
    [self.view addSubview:scroll];
    [scroll addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [scroll.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor],
        [scroll.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [scroll.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [scroll.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [stack.topAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.topAnchor constant:14],
        [stack.leadingAnchor constraintEqualToAnchor:scroll.frameLayoutGuide.leadingAnchor constant:12],
        [stack.trailingAnchor constraintEqualToAnchor:scroll.frameLayoutGuide.trailingAnchor constant:-12],
        [stack.bottomAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.bottomAnchor constant:-28]
    ]];

    [stack addArrangedSubview:[self privacyHeroCard]];
    [stack addArrangedSubview:[self privacyPanelWithTitle:@"Data Poura Stores" body:@"Poura stores the Coffee Beans, Brew Tries, Taste Notes, ratings, flavor tags, and simple Taste Profile statistics you enter in the app. Optional bean and brew photos and voice tasting notes are also saved locally on your device."]];
    [stack addArrangedSubview:[self privacyPanelWithTitle:@"Local Accounts" body:@"Anyone using this device can open a local account with its email or nickname and any nonempty password. Journal entries, attachments, Coins and suggestions belong to that account."]];
    [stack addArrangedSubview:[self privacyPanelWithTitle:@"Online Services" body:@"When you open the main screen, Poura sends your email or nickname, app version, device identifier and available push token to its service to load your web experience. Online purchases send their receipt and order information for verification."]];
    [stack addArrangedSubview:[self privacyPanelWithTitle:@"Tracking and Selling Data" body:@"Poura does not track you across apps or websites, does not show advertising, and does not sell your personal information."]];
    [stack addArrangedSubview:[self privacyPanelWithTitle:@"Deleting Your Data" body:@"Clear All Data in Settings clears your journal. Delete Account in Taste permanently removes the account, its journal, attachments, suggestions and remaining Coins."]];
    [stack addArrangedSubview:[self privacyPanelWithTitle:@"Policy Updates" body:@"Changes to how Poura handles local accounts and journal data will be described here."]];
}

- (UIView *)privacyHeroCard {
    UIView *card = [[UIView alloc] init];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    [PouraTheme pouraStyleStoryCard:card];

    UIView *iconWrap = [[UIView alloc] init];
    iconWrap.translatesAutoresizingMaskIntoConstraints = NO;
    iconWrap.backgroundColor = [PouraTheme pouraCoffeeWashColor];
    iconWrap.layer.cornerRadius = 30;
    UIImageView *icon = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"lock.shield.fill"]];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    icon.tintColor = [PouraTheme pouraCoffeeBrown];
    [iconWrap addSubview:icon];

    UILabel *title = [PouraTheme pouraLabelWithText:@"Privacy Policy" font:[UIFont systemFontOfSize:30 weight:UIFontWeightBold] color:UIColor.labelColor];
    UILabel *date = [PouraTheme pouraLabelWithText:@"Last updated: May 18, 2026" font:[UIFont systemFontOfSize:14 weight:UIFontWeightMedium] color:UIColor.secondaryLabelColor];
    UILabel *body = [PouraTheme pouraLabelWithText:@"Poura is designed as a local hand-brew coffee journal. Your notes are meant to stay close to your cup." font:[UIFont systemFontOfSize:16 weight:UIFontWeightMedium] color:UIColor.secondaryLabelColor];
    UIStackView *copy = PouraStoryStack(6);
    [copy addArrangedSubview:title];
    [copy addArrangedSubview:date];
    [copy addArrangedSubview:body];

    UIStackView *row = [[UIStackView alloc] initWithArrangedSubviews:@[iconWrap, copy]];
    row.translatesAutoresizingMaskIntoConstraints = NO;
    row.axis = UILayoutConstraintAxisHorizontal;
    row.spacing = 15;
    row.alignment = UIStackViewAlignmentTop;
    [card addSubview:row];
    [NSLayoutConstraint activateConstraints:@[
        [iconWrap.widthAnchor constraintEqualToConstant:60],
        [iconWrap.heightAnchor constraintEqualToConstant:60],
        [icon.widthAnchor constraintEqualToConstant:26],
        [icon.heightAnchor constraintEqualToConstant:26],
        [icon.centerXAnchor constraintEqualToAnchor:iconWrap.centerXAnchor],
        [icon.centerYAnchor constraintEqualToAnchor:iconWrap.centerYAnchor],
        [row.topAnchor constraintEqualToAnchor:card.topAnchor constant:22],
        [row.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:20],
        [row.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-20],
        [row.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-22]
    ]];
    return card;
}

- (UIView *)privacyPanelWithTitle:(NSString *)title body:(NSString *)body {
    UIView *card = [[UIView alloc] init];
    card.translatesAutoresizingMaskIntoConstraints = NO;
    [PouraTheme pouraStyleStoryCard:card];
    UILabel *titleLabel = [PouraTheme pouraLabelWithText:title font:[UIFont systemFontOfSize:20 weight:UIFontWeightBold] color:UIColor.labelColor];
    UILabel *bodyLabel = [PouraTheme pouraLabelWithText:body font:[UIFont systemFontOfSize:15 weight:UIFontWeightMedium] color:UIColor.secondaryLabelColor];
    UIStackView *stack = PouraStoryStack(8);
    [stack addArrangedSubview:titleLabel];
    [stack addArrangedSubview:bodyLabel];
    [card addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [stack.topAnchor constraintEqualToAnchor:card.topAnchor constant:18],
        [stack.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:18],
        [stack.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-18],
        [stack.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-18]
    ]];
    return card;
}

@end
