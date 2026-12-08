import XCTest
@testable import ComfyUI

/// What a history entry's nodes report, as ComfyUI 0.35.0 and VideoHelperSuite wrote it.
final class ComfyUIHistoryOutputTests: XCTestCase {

    private func outputs(_ json: String) throws -> [String: ComfyUIHistoryEntry.NodeOutput] {
        try JSONDecoder().decode(ComfyUIHistoryEntry.self, from: Data(#"{"outputs":\#(json)}"#.utf8)).outputs
    }

    /// `SaveVideo` reports its MP4 under `images`, with `animated`.
    func testCoreSaveVideoIsListedUnderImages() throws {
        let output = try XCTUnwrap(outputs(#"""
        {"5":{"images":[{"filename":"clip_00001_.mp4","subfolder":"video","type":"output"}],"animated":[true]}}
        """#)["5"])

        XCTAssertNil(output.videos)
        XCTAssertEqual(output.files.map(\.filename), ["clip_00001_.mp4"])
        XCTAssertEqual(output.files.first?.subfolder, "video")
        XCTAssertEqual(output.files.first?.type, "output")
    }

    /// `VHS_VideoCombine` reports under `gifs`, with fields of its own beside the three used here.
    func testVideoHelperSuiteVideoIsDecodedFromGifs() throws {
        let output = try XCTUnwrap(outputs(#"""
        {"8":{"gifs":[{"filename":"clip_00002.mp4","subfolder":"","type":"output","format":"video/h264-mp4",
                       "frame_rate":8.0,"workflow":"clip_00002.png","fullpath":"/srv/output/clip_00002.mp4"}]}}
        """#)["8"])

        XCTAssertNil(output.images)
        XCTAssertEqual(output.videos?.map(\.filename), ["clip_00002.mp4"])
        XCTAssertEqual(output.files.map(\.type), ["output"])
    }

    func testFilesListsImagesBeforeVideos() throws {
        let output = try XCTUnwrap(outputs(#"""
        {"9":{"gifs":[{"filename":"b.mp4","subfolder":"","type":"output"}],
              "images":[{"filename":"a.png","subfolder":"","type":"output"}]}}
        """#)["9"])

        XCTAssertEqual(output.files.map(\.filename), ["a.png", "b.mp4"])
    }

    /// A `gifs` value of another shape does not cost the prompt its images.
    func testUnreadableGifsValueIsIgnored() throws {
        let output = try XCTUnwrap(outputs(#"""
        {"9":{"gifs":["clip.mp4"],"images":[{"filename":"a.png","subfolder":"","type":"output"}]}}
        """#)["9"])

        XCTAssertNil(output.videos)
        XCTAssertEqual(output.files.map(\.filename), ["a.png"])
    }

    func testNodeWithoutFilesHasNone() throws {
        let output = try XCTUnwrap(outputs(#"{"3":{"text":["done"]}}"#)["3"])
        XCTAssertTrue(output.files.isEmpty)
    }
}
