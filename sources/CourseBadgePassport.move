module MyModule::CourseBadgePassport {

    use aptos_framework::signer;
    use std::string::String;
    use std::vector;

    /// Struct representing a course badge
    struct Badge has store, copy, drop {
        course_name: String,
        completion_date: u64,
        instructor: address,
    }

    /// Struct representing a user's passport containing all their badges
    struct Passport has store, key {
        owner: address,
        badges: vector<Badge>,
        total_badges: u64,
    }

    /// Error codes
    const E_PASSPORT_ALREADY_EXISTS: u64 = 1;
    const E_PASSPORT_NOT_FOUND: u64 = 2;
    const E_UNAUTHORIZED: u64 = 3;

    /// Function to create a new passport for a user
    public fun create_passport(user: &signer) {
        let user_addr = signer::address_of(user);
        
        // Ensure passport doesn't already exist
        assert!(!exists<Passport>(user_addr), E_PASSPORT_ALREADY_EXISTS);
        
        let passport = Passport {
            owner: user_addr,
            badges: vector::empty<Badge>(),
            total_badges: 0,
        };
        
        move_to(user, passport);
    }

    /// Function to award a badge to a user (called by instructor)
    public fun award_badge(
        instructor: &signer,
        student_address: address,
        course_name: String,
        completion_date: u64
    ) acquires Passport {
        let instructor_addr = signer::address_of(instructor);
        
        // Ensure the student has a passport
        assert!(exists<Passport>(student_address), E_PASSPORT_NOT_FOUND);
        
        let passport = borrow_global_mut<Passport>(student_address);
        
        let new_badge = Badge {
            course_name,
            completion_date,
            instructor: instructor_addr,
        };
        
        // Add badge to passport
        vector::push_back(&mut passport.badges, new_badge);
        passport.total_badges = passport.total_badges + 1;
    }
}