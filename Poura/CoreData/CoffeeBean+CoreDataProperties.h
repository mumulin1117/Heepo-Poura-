#pragma once
#import "CoffeeBean+CoreDataClass.h"

NS_ASSUME_NONNULL_BEGIN

@interface CoffeeBean (CoreDataProperties)

@property (nullable, nonatomic, copy) NSString *beanId;
@property (nullable, nonatomic, copy) NSString *name;
@property (nullable, nonatomic, copy) NSString *origin;
@property (nullable, nonatomic, copy) NSString *process;
@property (nullable, nonatomic, copy) NSString *roastLevel;
@property (nullable, nonatomic, copy) NSDate *roastDate;
@property (nullable, nonatomic, copy) NSDate *openedDate;
@property (nullable, nonatomic, copy) NSString *officialFlavorNotes;
@property (nullable, nonatomic, copy) NSString *userNotes;
@property (nullable, nonatomic, copy) NSDecimalNumber *remainingGrams;
@property (nullable, nonatomic, copy) NSNumber *rating;
@property (nullable, nonatomic, copy) NSDate *createdAt;
@property (nullable, nonatomic, copy) NSDate *updatedAt;

@end

NS_ASSUME_NONNULL_END
