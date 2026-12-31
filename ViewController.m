#import "ViewController.h"

static NSString * const VXPrefsPath = @"/var/mobile/Library/Preferences/com.versionx.manager.plist";

@interface ViewController ()
@property (nonatomic, strong) UITextField *versionField;
@property (nonatomic, strong) UITextField *buildField;
@property (nonatomic, strong) UILabel *statusLabel;
@end

@implementation ViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor systemGroupedBackgroundColor];
    self.title = @"VersionX";
    [self buildInterface];
    [self loadValues];
}

- (UILabel *)label:(NSString *)text size:(CGFloat)size weight:(UIFontWeight)weight color:(UIColor *)color {
    UILabel *label = [UILabel new];
    label.text = text;
    label.font = [UIFont systemFontOfSize:size weight:weight];
    label.textColor = color;
    return label;
}

- (UITextField *)field:(NSString *)placeholder {
    UITextField *field = [UITextField new];
    field.placeholder = placeholder;
    field.borderStyle = UITextBorderStyleRoundedRect;
    field.backgroundColor = UIColor.secondarySystemGroupedBackgroundColor;
    field.autocapitalizationType = UITextAutocapitalizationTypeNone;
    field.autocorrectionType = UITextAutocorrectionTypeNo;
    field.clearButtonMode = UITextFieldViewModeWhileEditing;
    field.font = [UIFont monospacedSystemFontOfSize:17 weight:UIFontWeightMedium];
    field.translatesAutoresizingMaskIntoConstraints = NO;
    [field.heightAnchor constraintEqualToConstant:48].active = YES;
    return field;
}

- (void)buildInterface {
    UIScrollView *scroll = [UIScrollView new];
    scroll.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:scroll];
    [NSLayoutConstraint activateConstraints:@[
        [scroll.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor],
        [scroll.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [scroll.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [scroll.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor]
    ]];

    UIStackView *stack = [[UIStackView alloc] init];
    stack.axis = UILayoutConstraintAxisVertical;
    stack.spacing = 18;
    stack.layoutMargins = UIEdgeInsetsMake(22, 20, 30, 20);
    stack.layoutMarginsRelativeArrangement = YES;
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    [scroll addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [stack.topAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.topAnchor],
        [stack.bottomAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.bottomAnchor],
        [stack.leadingAnchor constraintEqualToAnchor:scroll.frameLayoutGuide.leadingAnchor],
        [stack.trailingAnchor constraintEqualToAnchor:scroll.frameLayoutGuide.trailingAnchor]
    ]];

    UIView *hero = [UIView new];
    hero.backgroundColor = [UIColor colorWithRed:0.12 green:0.37 blue:0.95 alpha:1];
    hero.layer.cornerRadius = 24;
    hero.translatesAutoresizingMaskIntoConstraints = NO;
    [hero.heightAnchor constraintEqualToConstant:154].active = YES;

    UILabel *brand = [self label:@"VersionX" size:27 weight:UIFontWeightBold color:UIColor.whiteColor];
    UILabel *subtitle = [self label:@"iOS Version Manager" size:14 weight:UIFontWeightMedium color:[UIColor colorWithWhite:1 alpha:0.82]];
    UILabel *current = [self label:@"DISPLAYED SYSTEM VERSION" size:10 weight:UIFontWeightSemibold color:[UIColor colorWithWhite:1 alpha:0.75]];
    UIStackView *heroStack = [[UIStackView alloc] initWithArrangedSubviews:@[brand, subtitle, current]];
    heroStack.axis = UILayoutConstraintAxisVertical;
    heroStack.spacing = 7;
    heroStack.translatesAutoresizingMaskIntoConstraints = NO;
    [hero addSubview:heroStack];
    [NSLayoutConstraint activateConstraints:@[
        [heroStack.leadingAnchor constraintEqualToAnchor:hero.leadingAnchor constant:20],
        [heroStack.trailingAnchor constraintEqualToAnchor:hero.trailingAnchor constant:-20],
        [heroStack.centerYAnchor constraintEqualToAnchor:hero.centerYAnchor]
    ]];
    [stack addArrangedSubview:hero];

    [stack addArrangedSubview:[self label:@"Custom version" size:22 weight:UIFontWeightBold color:UIColor.labelColor]];
    [stack addArrangedSubview:[self label:@"Set the values shown by supported system version queries." size:14 weight:UIFontWeightRegular color:UIColor.secondaryLabelColor]];

    [stack addArrangedSubview:[self label:@"iOS VERSION" size:12 weight:UIFontWeightSemibold color:UIColor.secondaryLabelColor]];
    self.versionField = [self field:@"Example: 17.7.2"];
    [stack addArrangedSubview:self.versionField];

    [stack addArrangedSubview:[self label:@"BUILD NUMBER" size:12 weight:UIFontWeightSemibold color:UIColor.secondaryLabelColor]];
    self.buildField = [self field:@"Example: 21H221"];
    [stack addArrangedSubview:self.buildField];

    UIButton *apply = [UIButton buttonWithType:UIButtonTypeSystem];
    [apply setTitle:@"Apply version" forState:UIControlStateNormal];
    apply.titleLabel.font = [UIFont systemFontOfSize:17 weight:UIFontWeightSemibold];
    [apply setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    apply.backgroundColor = [UIColor systemBlueColor];
    apply.layer.cornerRadius = 15;
    [apply.heightAnchor constraintEqualToConstant:54].active = YES;
    [apply addTarget:self action:@selector(applyVersion) forControlEvents:UIControlEventTouchUpInside];
    [stack addArrangedSubview:apply];

    UIButton *reset = [UIButton buttonWithType:UIButtonTypeSystem];
    [reset setTitle:@"Restore original values" forState:UIControlStateNormal];
    reset.titleLabel.font = [UIFont systemFontOfSize:16 weight:UIFontWeightMedium];
    [reset.heightAnchor constraintEqualToConstant:44].active = YES;
    [reset addTarget:self action:@selector(resetVersion) forControlEvents:UIControlEventTouchUpInside];
    [stack addArrangedSubview:reset];

    self.statusLabel = [self label:@"Changes are applied to supported MobileGestalt queries." size:12 weight:UIFontWeightRegular color:UIColor.secondaryLabelColor];
    self.statusLabel.numberOfLines = 0;
    [stack addArrangedSubview:self.statusLabel];

    UIView *note = [UIView new];
    note.backgroundColor = UIColor.tertiarySystemGroupedBackgroundColor;
    note.layer.cornerRadius = 14;
    UILabel *noteText = [self label:@"Note: spoofing does not install another iOS release. Some apps may still detect the real OS version." size:13 weight:UIFontWeightRegular color:UIColor.secondaryLabelColor];
    noteText.numberOfLines = 0;
    noteText.translatesAutoresizingMaskIntoConstraints = NO;
    [note addSubview:noteText];
    [NSLayoutConstraint activateConstraints:@[
        [noteText.topAnchor constraintEqualToAnchor:note.topAnchor constant:13],
        [noteText.bottomAnchor constraintEqualToAnchor:note.bottomAnchor constant:-13],
        [noteText.leadingAnchor constraintEqualToAnchor:note.leadingAnchor constant:14],
        [noteText.trailingAnchor constraintEqualToAnchor:note.trailingAnchor constant:-14]
    ]];
    [stack addArrangedSubview:note];
}

- (void)loadValues {
    NSDictionary *prefs = [NSDictionary dictionaryWithContentsOfFile:VXPrefsPath] ?: @{};
    self.versionField.text = prefs[@"ProductVersion"] ?: @"";
    self.buildField.text = prefs[@"ProductBuildVersion"] ?: @"";
}

- (void)applyVersion {
    NSString *version = [self.versionField.text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
    NSString *build = [self.buildField.text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];

    if (version.length == 0 || build.length == 0) {
        self.statusLabel.text = @"Enter both an iOS version and a build number.";
        return;
    }

    NSRegularExpression *versionRegex = [NSRegularExpression regularExpressionWithPattern:@"^[0-9]+(\\.[0-9]+){1,2}$" options:0 error:nil];
    NSRegularExpression *buildRegex = [NSRegularExpression regularExpressionWithPattern:@"^[A-Za-z0-9.]+$" options:0 error:nil];
    if ([versionRegex numberOfMatchesInString:version options:0 range:NSMakeRange(0, version.length)] != 1 ||
        [buildRegex numberOfMatchesInString:build options:0 range:NSMakeRange(0, build.length)] != 1) {
        self.statusLabel.text = @"Invalid format. Example version: 17.7.2, build: 21H221.";
        return;
    }

    NSDictionary *prefs = @{@"ProductVersion": version, @"ProductBuildVersion": build};
    NSError *error = nil;
    NSData *data = [NSPropertyListSerialization dataWithPropertyList:prefs format:NSPropertyListBinaryFormat_v1_0 options:0 error:&error];
    if (!data || ![data writeToFile:VXPrefsPath options:NSDataWritingAtomic error:&error]) {
        self.statusLabel.text = [NSString stringWithFormat:@"Could not save settings: %@", error.localizedDescription ?: @"unknown error"];
        return;
    }
    self.statusLabel.text = @"Saved. Respring or restart the target app to refresh cached system values.";
}

- (void)resetVersion {
    NSError *error = nil;
    if ([[NSFileManager defaultManager] fileExistsAtPath:VXPrefsPath]) {
        [[NSFileManager defaultManager] removeItemAtPath:VXPrefsPath error:&error];
    }
    self.versionField.text = @"";
    self.buildField.text = @"";
    self.statusLabel.text = error ? error.localizedDescription : @"Original values restored. Respring to refresh cached values.";
}

@end
