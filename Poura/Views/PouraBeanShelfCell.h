#pragma once
#import <UIKit/UIKit.h>
#import "CoffeeBean+CoreDataClass.h"

@interface PouraBeanShelfCell : UITableViewCell
- (void)steepWithCoffeeBean:(CoffeeBean *)pouraBean latestBrewTrace:(NSString *)pouraLatestBrewTrace;
@end
