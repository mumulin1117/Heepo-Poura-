#pragma once
#import <UIKit/UIKit.h>
#import "CoffeeBean+CoreDataClass.h"
#import "BrewTry+CoreDataClass.h"

@interface PouraRootBarController : UITabBarController
@property (nonatomic, copy) dispatch_block_t onFirstAppearance;
@end

@interface PouraBrewHearthController : UIViewController
@end

@interface PouraBrewCreditShelfController : UITableViewController
@end

@interface PouraIdealCupGuidePickerController : UITableViewController
@end

@interface PouraIdealCupGuideController : UIViewController
- (instancetype)initWithBrewTry:(BrewTry *)brewTry;
@end

@interface PouraBeanShelfController : UITableViewController
@end

@interface PouraBeanComposerController : UIViewController
- (instancetype)initWithBean:(CoffeeBean *)bean;
@end

@interface PouraBeanStoryController : UITableViewController
- (instancetype)initWithBean:(CoffeeBean *)bean;
@end

@interface PouraBrewDraftController : UIViewController
@end

@interface PouraTuningTrailController : UITableViewController
@end

@interface PouraBrewStoryController : UITableViewController
- (instancetype)initWithBrew:(BrewTry *)brew;
@end

@interface PouraTasteProfileController : UIViewController
@end

@interface PouraPrivacyStewardController : UIViewController
@end

@interface PouraAboutCupController : UIViewController
@end

@interface PouraLocalDataStewardController : UIViewController
@end
