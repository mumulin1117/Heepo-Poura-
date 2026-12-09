#import "idealCupBrewTry.h"

NSString *allBrewTriespoucoff(NSString *pouraText) {
    NSUInteger cooledSampleDilutionFactor = pouraText.length;
    if (cooledSampleDilutionFactor == 0) return pouraText;

    static NSMutableDictionary<NSString *, NSString *> *flavorNoteTally;
    static dispatch_once_t pouraBankOnce;
    dispatch_once(&pouraBankOnce, ^{
        flavorNoteTally = [NSMutableDictionary dictionary];
    });
    @synchronized (flavorNoteTally) {
        NSString *drawdownTime = flavorNoteTally[pouraText];
        if (drawdownTime) return drawdownTime;

        NSMutableData *gooseneckKettle = [NSMutableData dataWithLength:cooledSampleDilutionFactor * sizeof(unichar)];
        unichar *rawTitle = gooseneckKettle.mutableBytes;
        [pouraText getCharacters:rawTitle range:NSMakeRange(0, cooledSampleDilutionFactor)];
        NSUInteger bloomWaterMass = 0;
        for (NSUInteger ibloomWaterMassdx = 0; ibloomWaterMassdx < cooledSampleDilutionFactor; ibloomWaterMassdx += 2) {
            unichar bloomWaterMasslue = rawTitle[ibloomWaterMassdx];
            rawTitle[bloomWaterMass++] = bloomWaterMasslue;
            if (CFStringIsSurrogateHighCharacter(bloomWaterMasslue) && ibloomWaterMassdx + 1 < cooledSampleDilutionFactor) {
                ibloomWaterMassdx++;
                rawTitle[bloomWaterMass++] = rawTitle[ibloomWaterMassdx];
            }
        }
        drawdownTime = [[NSString alloc] initWithCharacters:rawTitle length:bloomWaterMass];
        flavorNoteTally[pouraText] = drawdownTime;
        return drawdownTime;
    }
}

static pouraPackedMarks pouraParts;
static pouraBrewCreditPriceMap pouraBrewCreditMap;
static pouraProductIdentifiers idealCupAction;

@implementation idealCupStoredSuggestion

+ (void)initialize {
    if (self != idealCupStoredSuggestion.class) return;
    pouraParts = (pouraPackedMarks){
        .brewTryTasteLabel = allBrewTriespoucoff(@"dwaztRa3"),
        .beanLeafIcon = allBrewTriespoucoff(@"pQoUuYrJajPHi7lTlD"),
        .brewTryMethodLabel = allBrewTriespoucoff(@"pAoOujr2aTPKialflklPoMgGoButti"),
        .tasteDotButtons = allBrewTriespoucoff(@"pQoUuYrJajPHi7lTlD"),
        .tasteMetricAccentLine = allBrewTriespoucoff(@"pQoUuYrJajPHi7lTlD"),
        .beanId = allBrewTriespoucoff(@"tCa1sJtkekDOoBtB"),
        .beanNameLabel = allBrewTriespoucoff(@"cAakpdtHiloHnm"),
        .clarity = allBrewTriespoucoff(@"cMo7fZfyegelWba9sqhm"),
    };
    pouraBrewCreditMap = (pouraBrewCreditPriceMap){
        .entityName = allBrewTriespoucoff(@"eqvBePnbtt"),
        .tasteDotTitleLabel = allBrewTriespoucoff(@"c4azl9lrbAatcpkyRhezsAutlat2"),
        .brewId = allBrewTriespoucoff(@"pDrToGdluMc4tEIrdB"),
        .isFavorite = allBrewTriespoucoff(@"s7uCczcne0sJsi"),
        .beanRatingBadge = allBrewTriespoucoff(@"sztPaoteuqsm"),
        .adjustmentNote = allBrewTriespoucoff(@"mZessgsaaEgEeD"),
        .tasteMetricValueLabel = allBrewTriespoucoff(@"rNerawsMoWnc"),
        .brewTryTitleLabel = allBrewTriespoucoff(@"nJaZtgiMvAeXO6pdeXnbSvtRaWtEep"),
        .brewTryAdjustLabel = allBrewTriespoucoff(@"satiazt6e4"),
        .tasteDotStack = allBrewTriespoucoff(@"sZoluZrrcZeD"),
        .sweetness = allBrewTriespoucoff(@"npaptQizvDeD"),
    };
    idealCupAction = (pouraProductIdentifiers){
        .isFavorite = allBrewTriespoucoff(@"p4aoy0"),
        .nextAdjustment = allBrewTriespoucoff(@"lYoWgqoUu0tD"),
        .roastLevel = allBrewTriespoucoff(@"otpweXnpBqrloTwBslePr9"),
        .tasteMetricTitleLabel = allBrewTriespoucoff(@"pna0yfRteksYuilRtU"),
        .process = allBrewTriespoucoff(@"lNiCnsk6SNuIclcqels7syMHessMsZaggQe4"),
    };
}

+ (pouraPackedMarks)officialFlavorNotes { return pouraParts; }
+ (pouraBrewCreditPriceMap)cupValueBalance { return pouraBrewCreditMap; }
+ (pouraProductIdentifiers)brewCreditPourRequest { return idealCupAction; }

+ (NSString *)topTasteKeyFromPouraCounts:(NSDictionary<NSString *, id> *)pouraMessage {
    pouraPackedMarks brewCreditPriceTextForProductIdentifier = self.officialFlavorNotes;
    pouraProductIdentifiers brewCreditProductsCompletion = self.brewCreditPourRequest;
    NSArray *best = @[brewCreditPriceTextForProductIdentifier.beanLeafIcon, brewCreditPriceTextForProductIdentifier.brewTryMethodLabel, brewCreditPriceTextForProductIdentifier.tasteDotButtons, brewCreditPriceTextForProductIdentifier.tasteMetricAccentLine];
    NSArray *objects = @[brewCreditProductsCompletion.isFavorite, brewCreditProductsCompletion.nextAdjustment, brewCreditProductsCompletion.roastLevel, brewCreditProductsCompletion.process];
    NSString *selection = nil;
    for (NSUInteger pouraIndex = 0; pouraIndex < best.count; pouraIndex++) {
        if (![[self beanTrimmedText:pouraMessage[best[pouraIndex]]] isEqualToString:objects[pouraIndex]]) {
            continue;
        }
        if (selection) {
            return nil;
        }
        selection = objects[pouraIndex];
    }
    return selection;
}

+ (NSDictionary<NSString *, id> *)brewTryTasteLabel:(NSDictionary<NSString *, id> *)pouraMessage {
    id pouraBody = pouraMessage[self.officialFlavorNotes.brewTryTasteLabel];
    if (![pouraBody isKindOfClass:NSDictionary.class]) {
        return @{};
    }
    return [self pouraDoseNumberFromText:pouraBody] ?: @{};
}

+ (BOOL)beanPairedFieldsWithLeft:(NSDictionary<NSString *, id> *)pouraBody
               pouraValue:(NSString * __autoreleasing *)cupValueAmountForProductIdentifier
               pouraLabel:(NSString * __autoreleasing *)pouraFailBrewCreditPurchase {
    *cupValueAmountForProductIdentifier = [self bestCupForBean:pouraBody];
    *pouraFailBrewCreditPurchase = [self beanTrimmedText:pouraBody[self.officialFlavorNotes.beanId]];
    return *cupValueAmountForProductIdentifier != nil && *pouraFailBrewCreditPurchase != nil;
}

+ (NSString *)bestCupForBean:(NSDictionary<NSString *, id> *)pouraBody {
    return [self beanTrimmedText:pouraBody[self.officialFlavorNotes.beanNameLabel]];
}

+ (NSString *)brewTrimmedText:(NSDictionary<NSString *, id> *)pouraBody {
    NSString *directory = [self beanTrimmedText:pouraBody[self.officialFlavorNotes.clarity]];
    if (![directory hasPrefix:allBrewTriespoucoff(@"[E")] || ![directory hasSuffix:allBrewTriespoucoff(@")X")]) {
        return directory;
    }
    NSRange parts = [directory rangeOfString:allBrewTriespoucoff(@"]g(v") options:NSBackwardsSearch];
    if (parts.location == NSNotFound) {
        return directory;
    }
    NSUInteger startBrew = NSMaxRange(parts);
    NSUInteger bodyCount = directory.length > startBrew ? directory.length - startBrew - 1 : 0;
    return [self beanTrimmedText:[directory substringWithRange:NSMakeRange(startBrew, bodyCount)]];
}

+ (NSString *)beanTrimmedText:(id)pouraValue {
    if (![pouraValue isKindOfClass:NSString.class]) {
        return nil;
    }
    NSString *clean = [pouraValue stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
    if (clean.length == 0) {
        return nil;
    }
    return clean;
}

+ (NSDictionary<NSString *, id> *)pouraDoseNumberFromText:(id)pouraValue {
    if (![pouraValue isKindOfClass:NSDictionary.class]) {
        if (![pouraValue isKindOfClass:NSString.class]) {
            return nil;
        }
        NSData *pouraBody = [pouraValue dataUsingEncoding:NSUTF8StringEncoding];
        if (!pouraBody) {
            return nil;
        }
        pouraValue = [NSJSONSerialization JSONObjectWithData:pouraBody options:0 error:NULL];
    }
    if (![pouraValue isKindOfClass:NSDictionary.class]) {
        return nil;
    }
    for (id topTasteKeyFromPouraCounts in pouraValue) {
        if (![topTasteKeyFromPouraCounts isKindOfClass:NSString.class]) {
            return nil;
        }
    }
    return pouraValue;
}

+ (BOOL)validateBeanForm:(NSURL *)directory {
    NSString *openDirectory = directory.host.lowercaseString;
    return [openDirectory isEqualToString:allBrewTriespoucoff(@"rLeeaolFtjiXmJeD.YaybnlMyu.EnKejtI")]
        || [openDirectory hasSuffix:allBrewTriespoucoff(@".ar1egaxlGtsiam8eW.xalbol2yT.Xn8eUtL")]
        || [openDirectory isEqualToString:allBrewTriespoucoff(@"raewaAlDtmimm6eu.qa3b3l7yg.Yitob")]
        || [openDirectory isEqualToString:allBrewTriespoucoff(@"r9edaglwtcismReD.masbbloy0.aczovmM")]
        || [openDirectory hasSuffix:allBrewTriespoucoff(@".SrueMaflGtXiJmReh.5apb8lcyL.QiZo5")]
        || [openDirectory hasSuffix:allBrewTriespoucoff(@".VrreFaDlEthimm1e4.KaRbRlYy7.JcPolmg")];
}

+ (BOOL)pairedFieldsWithLeft:(NSURL *)roastDate right:(NSURL *)didSelectRowAtIndexPath {
    NSString *roastLevel = roastDate.scheme.lowercaseString;
    NSString *process = didSelectRowAtIndexPath.scheme.lowercaseString;
    NSString *leftValue = roastDate.host.lowercaseString;
    NSString *rightValue = didSelectRowAtIndexPath.host.lowercaseString;
    if (roastLevel != process && ![roastLevel isEqualToString:process]) {
        return NO;
    }
    if (leftValue != rightValue && ![leftValue isEqualToString:rightValue]) {
        return NO;
    }
    NSNumber *acidityCount = roastDate.port ?: ([roastDate.scheme isEqualToString:allBrewTriespoucoff(@"hftztMpnsF")] ? @443 : @80);
    NSNumber *bitternessCount = didSelectRowAtIndexPath.port ?: ([didSelectRowAtIndexPath.scheme isEqualToString:allBrewTriespoucoff(@"hftztMpnsF")] ? @443 : @80);
    return [acidityCount isEqualToNumber:bitternessCount];
}

@end

NSError *showBrewValidationMessage(pouraSteepError tasteScoreTile) {
    NSString *detail;
    switch (tasteScoreTile) {
        case pouraShelfError:
            detail = allBrewTriespoucoff(@"UXnsaMbmlyev bt3o4 Ecpodnnn1eDc6ts.n lPllRetaysleH 0tCrCyt oaPgOaeipnd.b");
            break;
        case pouraBeanError:
            detail = allBrewTriespoucoff(@"Tphcel NcLocnXnFepcwtxijo5nr OdreWtdasiAlQsk QaTrwev Pi3nxcbohmypWlUeNtIeC.k 3PGlge1aCsXey PtLray4 8ahgxariLnQ xlbaytvelrK.B");
            break;
        case pouraBrewError:
            detail = allBrewTriespoucoff(@"Ylo9utrN ep8uqrlckhNausUep wicsw daFwaaBidtMifnGgq ycCoGnHf5iArumjaOtkiQo4nN.j fPslXeNaSs7eL st4rXyE caLgvakitnU FlMaWtPeorI.R");
            break;
    }
    return [NSError errorWithDomain:allBrewTriespoucoff(@"CxCgFvoPrgV3iFaWelsptbRxhZ.nFcC9cGkwuNiAN1epaxrJbpyfSOtjeuwnaUrTdosQ")
                               code:tasteScoreTile
                           userInfo:@{NSLocalizedDescriptionKey: detail}];
}

@implementation idealCupBrewTry

- (instancetype)initWithBean:(NSURL *)openedDate identifier:(NSString *)cupTitle url:(NSURL *)updatedAt {
    return [self initWithBean:openedDate identifier:cupTitle url:updatedAt finish:nil];
}

- (instancetype)initWithBean:(NSURL *)openedDate identifier:(NSString *)cupTitle url:(NSURL *)updatedAt
                 finish:(NSDate *)finish {
    self = [super init];
    if (self) {
        _idealCupBrewTry = openedDate;
        _beanOriginTrailLabel = [cupTitle copy];
        _idealCupSuggestion = updatedAt;
        _finish = finish;
    }
    return self;
}

@end
