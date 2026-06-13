import XCTest
@testable import PersistenceKit

final class UniversityDTOTests: XCTestCase {

    func test_decoding_mapsHyphenatedAndSnakeCaseKeys() throws {
        let json = Data("""
        [
            {
                "name": "United Arab Emirates University",
                "country": "United Arab Emirates",
                "alpha_two_code": "AE",
                "state-province": "Abu Dhabi",
                "domains": ["uaeu.ac.ae"],
                "web_pages": ["http://www.uaeu.ac.ae/"]
            },
            {
                "name": "Zayed University",
                "country": "United Arab Emirates",
                "alpha_two_code": "AE",
                "state-province": null,
                "domains": ["zu.ac.ae"],
                "web_pages": ["http://www.zu.ac.ae/"]
            }
        ]
        """.utf8)

        let dtos = try JSONDecoder().decode([UniversityDTO].self, from: json)

        XCTAssertEqual(dtos.count, 2)
        XCTAssertEqual(dtos[0].stateProvince, "Abu Dhabi")
        XCTAssertNil(dtos[1].stateProvince)
        XCTAssertEqual(dtos[0].alphaTwoCode, "AE")
        XCTAssertEqual(dtos[0].webPages, ["http://www.uaeu.ac.ae/"])
    }

    func test_toDomain_mapsAllFields() throws {
        let dto = UniversityDTO(
            name: "Test University",
            country: "United Arab Emirates",
            alphaTwoCode: "AE",
            stateProvince: nil,
            domains: nil,
            webPages: nil
        )

        let university = dto.toDomain()

        XCTAssertEqual(university.name, "Test University")
        XCTAssertEqual(university.domains, [])
        XCTAssertEqual(university.webPages, [])
        XCTAssertNil(university.stateProvince)
    }
}
