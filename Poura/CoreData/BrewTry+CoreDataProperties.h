#pragma once
#import "BrewTry+CoreDataClass.h"

NS_ASSUME_NONNULL_BEGIN

@interface BrewTry (CoreDataProperties)

@property (nullable, nonatomic, copy) NSString *brewId;
@property (nullable, nonatomic, copy) NSString *beanId;
@property (nullable, nonatomic, copy) NSString *beanName;
@property (nullable, nonatomic, copy) NSString *method;
@property (nullable, nonatomic, copy) NSString *grinderSetting;
@property (nullable, nonatomic, copy) NSDecimalNumber *coffeeDose;
@property (nullable, nonatomic, copy) NSDecimalNumber *waterAmount;
@property (nullable, nonatomic, copy) NSDecimalNumber *waterTemperature;
@property (nullable, nonatomic, copy) NSDecimalNumber *brewTimeSeconds;
@property (nullable, nonatomic, copy) NSDecimalNumber *ratio;
@property (nullable, nonatomic, copy) NSString *adjustmentNote;
@property (nullable, nonatomic, copy) NSString *tasteNote;
@property (nullable, nonatomic, copy) NSString *nextAdjustment;
@property (nullable, nonatomic, copy) NSNumber *acidity;
@property (nullable, nonatomic, copy) NSNumber *sweetness;
@property (nullable, nonatomic, copy) NSNumber *bitterness;
@property (nullable, nonatomic, copy) NSNumber *body;
@property (nullable, nonatomic, copy) NSNumber *clarity;
@property (nullable, nonatomic, copy) NSNumber *finish;
@property (nullable, nonatomic, copy) NSNumber *rating;
@property (nullable, nonatomic, copy) NSString *flavorTags;
@property (nullable, nonatomic, copy) NSNumber *isFavorite;
@property (nullable, nonatomic, copy) NSDate *createdAt;
@property (nullable, nonatomic, copy) NSDate *updatedAt;

@end

NS_ASSUME_NONNULL_END
