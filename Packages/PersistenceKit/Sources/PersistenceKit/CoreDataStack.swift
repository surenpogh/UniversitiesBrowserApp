import CoreData

public final class CoreDataStack: @unchecked Sendable {

    public let container: NSPersistentContainer

    public init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "Universities", managedObjectModel: Self.model)

        if inMemory {
            let description = NSPersistentStoreDescription()
            description.url = URL(fileURLWithPath: "/dev/null")
            container.persistentStoreDescriptions = [description]
        }

        container.loadPersistentStores { _, error in
            if let error {
                assertionFailure("Failed to load persistent store: \(error)")
            }
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
    }

    private static let model: NSManagedObjectModel = {
        let entity = NSEntityDescription()
        entity.name = "CDUniversity"
        entity.managedObjectClassName = NSStringFromClass(CDUniversity.self)

        func attribute(
            _ name: String,
            _ type: NSAttributeType,
            optional: Bool = false
        ) -> NSAttributeDescription {
            let attribute = NSAttributeDescription()
            attribute.name = name
            attribute.attributeType = type
            attribute.isOptional = optional
            return attribute
        }

        entity.properties = [
            attribute("name", .stringAttributeType),
            attribute("country", .stringAttributeType),
            attribute("alphaTwoCode", .stringAttributeType),
            attribute("stateProvince", .stringAttributeType, optional: true),
            attribute("domainsData", .binaryDataAttributeType, optional: true),
            attribute("webPagesData", .binaryDataAttributeType, optional: true),
            attribute("sortIndex", .integer64AttributeType)
        ]

        let model = NSManagedObjectModel()
        model.entities = [entity]
        return model
    }()
}

@objc(CDUniversity)
final class CDUniversity: NSManagedObject {
    @NSManaged var name: String
    @NSManaged var country: String
    @NSManaged var alphaTwoCode: String
    @NSManaged var stateProvince: String?
    @NSManaged var domainsData: Data?
    @NSManaged var webPagesData: Data?
    @NSManaged var sortIndex: Int64
}
