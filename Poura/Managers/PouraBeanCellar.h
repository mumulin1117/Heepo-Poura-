#pragma once
#import <Foundation/Foundation.h>
#import "CoffeeBean+CoreDataClass.h"

NS_ASSUME_NONNULL_BEGIN

@interface PouraBeanCellar : NSObject

@property (class, nonatomic, readonly) PouraBeanCellar *sharedCellar;

- (NSArray<CoffeeBean *> *)allShelfBeans;
- (nullable CoffeeBean *)freshestShelfBean;
- (nullable CoffeeBean *)beanFromShelfWithId:(NSString *)pouraBeanId;
- (CoffeeBean *)beginBeanCard;
- (void)shelveBean:(CoffeeBean *)pouraBean;
- (void)discardBeanAndItsBrews:(CoffeeBean *)pouraBean;

@end

NS_ASSUME_NONNULL_END
